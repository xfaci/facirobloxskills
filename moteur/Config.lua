-- Backstage.Props holds Model templates. models maps each template name to its pool size.
-- sets: one lighting setup per place in the story. clock = Lighting.ClockTime, bright = Brightness,
-- amb / out = Ambient / OutdoorAmbient, exposure = ExposureCompensation, grade = an entry of Director GRADES.
-- Indoors, keep the ambient dark and let the set's own lamps (shadows on) light the faces.
return {
    parts = {},
    models = {},
    sets = {
        default = {clock = 14, bright = 2, amb = "#5F554B", out = "#8C8782"},
        day = {clock = 13, bright = 2.2, amb = "#6E7380", out = "#8A93A6", grade = "day"},
        indoor = {clock = 10, bright = 2, amb = "#34302E", out = "#4A4B52", grade = "indoor"},
        sunset = {clock = 17.6, bright = 1.5, amb = "#4A3038", out = "#8A5A50", grade = "sunset"},
        night = {clock = 22, bright = 1.4, amb = "#343B56", out = "#41485B", grade = "cold"},
    },
}
