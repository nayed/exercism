package collatzconjecture

import (
	"errors"
)

var e = errors.New("Number must be positive.")

func CollatzConjecture(n int) (int, error) {

	if n <= 0 {
		return n, e
	}

	var steps int

	for ; n != 1; steps++ {
		if (n % 2) == 0 {
			n = n / 2
		} else {
			n = (n * 3) + 1
		}
	}

	return steps, nil
}
