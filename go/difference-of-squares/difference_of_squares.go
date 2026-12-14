package differenceofsquares

func SquareOfSum(n int) int {
	var result int
	for i := 1; i <= n; i++ {
		result += i
	}
	return result * result
}

func SumOfSquares(n int) int {
	var result int
	for i := 1; i <= n; i++ {
		result += i * i
	}
	return result
}

func Difference(n int) int {
	return SquareOfSum(n) - SumOfSquares(n)
}
