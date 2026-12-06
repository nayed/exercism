package raindrops

import (
	"strconv"
	"strings"
)

var drops = []struct {
	factor int
	sound  string
}{
	{3, "Pling"},
	{5, "Plang"},
	{7, "Plong"},
}

func Convert(number int) string {
	var song strings.Builder

	for _, drop := range drops {
		if number%drop.factor == 0 {
			song.WriteString(drop.sound)
		}
	}

	if song.Len() != 0 {
		return song.String()
	}
	return strconv.Itoa(number)
}
