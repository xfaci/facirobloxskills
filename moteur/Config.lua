-- Backstage.Props holds Model templates. models maps each template name to its pool size.
return {
    parts = {},
    models = {},
    sets = {
        default = {clock = 14, bright = 2, amb = "#5F554B", out = "#8C8782"},
        night = {clock = 22, bright = 1.4, amb = "#343B56", out = "#41485B", grade = "cold"},
    },
}
