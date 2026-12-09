## SLiM 6.0 recipe 14.14: Visualizing linkage disequilibrium
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_14_script <- slim_script(

    slim_block(initialize(), {
        setSeed(1678754586412584448)
        defineConstant("L", 10000000)
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", asFloat(1), "f", 0.1) %.% color = "red"
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
    }),

    slim_block(5000, late(), {
        mut1 = sample(p1.haplosomes, 1) %.% addNewDrawnMutation(m2, asInteger(L/2))
        defineGlobal("MUT1", mut1)
    }),

    slim_block(5000, 10000, late(), {
        allMutsMAF = sim.mutations[sim.mutationFrequencies(p1) >= 0.1]
        muts = sortBy(allMutsMAF, "position")
        if (size(muts) == 0) return
        if (!MUT1.isSegregating) {
            catn("The focal mutation fixed or was lost.")
            sim.simulationFinished()
            return
        }
        ld = calcLD_D(MUT1, muts) * 10
        r = calcLD_Rsquared(MUT1, muts, squared = F)
        r2 = calcLD_Rsquared(MUT1, muts)
        p = muts.position
        plot = slimgui.createPlot("LD versus R2", xrange = c(0, L - 1), yrange = c(-1, 1), xlab = "tick", ylab = "metric", width = 800, height = 300)
        plot.abline(v = MUT1.position, color = "red", lwd = 2)
        plot.points(p, ld, symbol = 16, color = "cornflowerblue", size = 0.5, alpha = 0.1)
        plot.points(p, r, symbol = 16, color = "chartreuse3", size = 0.5, alpha = 0.1)
        plot.points(p, r2, symbol = 16, color = "black", size = 0.5, alpha = 0.1)
        f = rep(1/201, 201)
        plot.lines(p, filter(ld, f, outside = T), color = "cornflowerblue", lwd = 2)
        plot.lines(p, filter(r, f, outside = T), color = "chartreuse3", lwd = 2)
        plot.lines(p, filter(r2, f, outside = T), color = "black", lwd = 2)
        plot.addLegend("topRight")
        plot.legendPointEntry("R2", symbol = 16, color = "black", size = 0.5)
        plot.legendPointEntry("R", symbol = 16, color = "chartreuse3", size = 0.5)
        plot.legendPointEntry("LD*10", symbol = 16, color = "cornflowerblue", size = 0.5)
    })
)

attr(recipe_14_14_script, "original_slim") <- slimr::slim_get_recipe("14.14")
