## SLiM 6.0 recipe 14.6: Tracking local ancestry along the chromosome
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_6_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("Z", 1000000000)
        defineConstant("I", 1000000)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        initializeMutationType("m3", 0.5, "f", asFloat(0))
        initializeMutationType("m4", 0.5, "e", 0.5)
        c(m1, m2, m3, m4) %.% color = c("red", "green", "blue", "white")
        c(m1, m2, m3) %.% convertToSubstitution = F
        initializeGenomicElementType("g1", m4, asFloat(1))
        initializeGenomicElement(g1, 0, Z)
        initializeMutationRate(0)
        initializeRecombinationRate(1e-09)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        sim.addSubpop("p2", 500)
        sim.addSubpop("p3", 500)
        positions = seq(from = 0, to = Z, by = I)
        defineConstant("M", size(positions))
        catn("Modeling " + M + " ancestry markers.")
        for (subpop in slimr_zip(c(p1, p2, p3), muttype = c(m1, m2, m3), symbol = c("M1", "M2", "M3"))) {
            haplosomes = subpop.haplosomes
            muts = haplosomes.addNewDrawnMutation(muttype, positions)
            defineConstant(symbol, muts)
            mut = haplosomes.addNewDrawnMutation(m4, integerDiv(Z, 2))
            catn("Beneficial mutation: s == " + mut.effectSize)
        }
        p1.setMigrationRates(p2, 0.01)
        p2.setMigrationRates(p3, 0.01)
        p3.setMigrationRates(p1, 0.01)
    }),

    slim_block(, 100000, late(), {
        if (exists("slimgui")) {
            plot = slimgui.createPlot("Local ancestry", c(0, 1), c(0, 1), xlab = "Position", ylab = "Ancestry fraction", width = 700, height = 250)
            plot.addLegend(labelSize = 14, graphicsWidth = 20)
            plot.legendLineEntry("p1 ancestry", "red", lwd = 3)
            plot.legendLineEntry("p2 ancestry", "green", lwd = 3)
            plot.legendLineEntry("p3 ancestry", "blue", lwd = 3)
            plot.abline(v = 0.5, color = "black", lwd = 2)
            for (col in slimr_zip(c(m1, m2, m3) %.% color, symbol = c("M1", "M2", "M3"))) {
                mutlist = executeLambda(symbol + ";")
                freqs = sim.mutationFrequencies(NULL, mutlist)
                plot.lines(seq(0, 1, length = size(freqs)), freqs, color = col, lwd = 3)
                plot.abline(h = mean(freqs), color = col)
            }
        }
        if (sim.countOfMutationsOfType(m4) == 0) sim.simulationFinished()
    })
)

attr(recipe_14_6_script, "original_slim") <- slimr::slim_get_recipe("14.6")
