package hamming

import "errors"

var ErrDifferentLengths = errors.New("strands must have equal length")

func Distance(a, b string) (int, error) {
	if len(a) != len(b) {
		return 0, ErrDifferentLengths
	}

	hammingDistance := 0

	for i := range a {
		if a[i] != b[i] {
			hammingDistance++
		}
	}

	return hammingDistance, nil
}
