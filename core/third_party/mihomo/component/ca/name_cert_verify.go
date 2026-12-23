package ca

import (
	"crypto/x509"
	"errors"
	"strings"
	"time"
)

// NewNameCertVerifier returns a verifier for a certificate chain and an explicit DNSName.
var errNoCertName = errors.New("tls: name-cert-verify has no name in it")

// certNames splits a list of names. No empty ones: x509 takes an empty name
// for "do not check the name".
func certNames(list string) (names []string) {
	for _, name := range strings.Split(list, ",") {
		if name = strings.TrimSpace(name); name != "" {
			names = append(names, name)
		}
	}
	return names
}

func NewNameCertVerifier(dnsName string, roots *x509.CertPool, now func() time.Time) func([]*x509.Certificate) error {
	return func(certificates []*x509.Certificate) error {
		if len(certificates) == 0 {
			return errors.New("tls: no peer certificates")
		}

		intermediates := x509.NewCertPool()
		for _, certificate := range certificates[1:] {
			intermediates.AddCert(certificate)
		}
		verifyOptions := x509.VerifyOptions{
			Roots:         roots,
			Intermediates: intermediates,
		}
		if now != nil {
			verifyOptions.CurrentTime = now()
		}
		err := errNoCertName
		for _, name := range certNames(dnsName) { // any of them will do, as in Xray
			verifyOptions.DNSName = name
			if _, err = certificates[0].Verify(verifyOptions); err == nil {
				return nil
			}
		}
		return err
	}
}
