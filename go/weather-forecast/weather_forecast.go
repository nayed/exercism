// Package weather provides tools about weather.
package weather

var (
	// CurrentCondition gives current weather condition.
	CurrentCondition string
	// CurrentLocation gives current GPS location.
	CurrentLocation string
)

// Forecast gives the current weather condition.
func Forecast(city, condition string) string {
	CurrentLocation, CurrentCondition = city, condition
	return CurrentLocation + " - current weather condition: " + CurrentCondition
}
