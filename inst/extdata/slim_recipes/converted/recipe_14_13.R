## SLiM 6.0 recipe 14.13: Using runs of homozygosity (ROH) to track inbreeding
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_13_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(5e-08)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 1000000000 - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 100)
        sim.addSubpop("p2", 100)
        sim.addSubpop("p3", 100)
        p1.setMigrationRates(p2, 0.1)
        p2.setMigrationRates(p1, 0.001)
        p1.setMigrationRates(p3, 0.001)
        p3.setMigrationRates(p1, 0.1)
        for (subpop in c(p1, p2, p3)) {
            subpop.setValue("FROH_hist", float(0))
            subpop.setValue("FROH_hist_tick", integer(0))
        }
    }),

    slim_block(500, early(), {
        p2.setSubpopulationSize(20)
    }),

    slim_block(700, early(), {
        p2.setSubpopulationSize(100)
    }),

    slim_block(1400, early(), {
        p3.setSubpopulationSize(20)
    }),

    slim_block(1600, early(), {
        p3.setSubpopulationSize(500)
    }),

    slim_block(100, 2000, late(), {
        if (exists("slimgui") & (community.tick%%10 == 0)) {
            plot = slimgui.createPlot("Froh history", xrange = c(1, community.estimatedLastTick()), yrange = c(asFloat(0), 0.5), xlab = "Tick", ylab = "Mean Froh", width = 500, height = 300)
            plot.addLegend("topRight")
            for (subpop in slimr_zip(c(p1, p2, p3), color = c("red", "cornflowerblue", "chartreuse3"))) {
                mean_FROH = calcMeanFroh(subpop.individuals)
                FROH_hist = c(subpop.getValue("FROH_hist"), mean_FROH)
                FROH_hist_tick = c(subpop.getValue("FROH_hist_tick"), community.tick)
                subpop.setValue("FROH_hist", FROH_hist)
                subpop.setValue("FROH_hist_tick", FROH_hist_tick)
                plot.lines(x = FROH_hist_tick, y = FROH_hist, color = color, lwd = asFloat(2))
                plot.legendLineEntry("p" + subpop.id, color, lwd = asFloat(2))
            }
        }
    })
)

attr(recipe_14_13_script, "original_slim") <- slimr::slim_get_recipe("14.13")
