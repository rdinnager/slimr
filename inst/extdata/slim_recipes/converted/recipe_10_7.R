## SLiM 6.0 recipe 10.7: Exploring the relationship between selection coefficient and dominance
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_10_7_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(0.1)
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m2, asFloat(1))
        initializeGenomicElement(g1, 0, 0)
        initializeRecombinationRate(asFloat(0))
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1, 1000000, early(), {
        defineGlobal("mutExists", sim.mutations.size() > 0)
    }),

    slim_block(mutation(m2), {
        if (mutExists) return(F)
        mut.setEffectSizeForTrait(NULL, runif(1, min = -asFloat(1), max = asFloat(1)))
        mut.setDominanceForTrait(NULL, runif(1))
        defineGlobal("mutExists", T)
        return(T)
    }),

    slim_block(late(), {
        if (community.tick%%10000 != 0) return
        plot = slimgui.createPlot("s ~ h (fixed mutations)", xrange = c(-1, 1), yrange = c(0, 1), xlab = "s (selection coefficient)", ylab = "h (dominance coefficient)", width = 400, height = 400)
        subs = sim.substitutions
        timeToFix = subs.fixationTick - subs.originTick
        colors = ifelse(timeToFix <= 200, "orchid", "violetred1")
        colors = ifelse(timeToFix <= 125, "cornflowerblue", colors)
        colors = ifelse(timeToFix <= 100, "chartreuse3", colors)
        colors = ifelse(timeToFix <= 75, "goldenrod1", colors)
        colors = ifelse(timeToFix <= 50, "sienna1", colors)
        colors = ifelse(timeToFix <= 35, "red", colors)
        plot.abline(v = asFloat(0), color = "gray")
        plot.points(x = subs.selectionCoeff, y = subs.dominance, symbol = 16, color = colors, size = 0.5, alpha = 0.3)
        plot.addLegend("topLeft", labelSize = 14)
        plot.legendTitleEntry("Ticks to fix:")
        plot.legendPointEntry("<= 35", symbol = 16, color = "red", size = 0.6)
        plot.legendPointEntry("<= 50", symbol = 16, color = "sienna1", size = 0.6)
        plot.legendPointEntry("<= 75", symbol = 16, color = "goldenrod1", size = 0.6)
        plot.legendPointEntry("<= 100", symbol = 16, color = "chartreuse3", size = 0.6)
        plot.legendPointEntry("<= 125", symbol = 16, color = "cornflowerblue", size = 0.6)
        plot.legendPointEntry("<= 200", symbol = 16, color = "orchid", size = 0.6)
        plot.legendPointEntry("> 200", symbol = 16, color = "violetred1", size = 0.6)
    })
)

attr(recipe_10_7_script, "original_slim") <- slimr::slim_get_recipe("10.7")
