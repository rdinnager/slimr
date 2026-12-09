## SLiM 6.0 recipe 9.12: Observing the site frequency spectrum (SFS) during selective sweeps
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_12_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("N", 1000)
        defineConstant("L", 10000000)
        defineConstant("MU", 1e-07)
        defineConstant("BINCOUNT", 100)
        initializeMutationRate(MU)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(initialize(), {
        expected = 1/(1:(2 * N - 1))
        expected = expected/sum(expected)
        expected = asInteger(round(expected * 10000000))
        bins = asInteger(round(repEach(1:(2 * N - 1), expected) * (BINCOUNT/(2 * N - 1))))
        tallies = tabulate(bins, maxbin = BINCOUNT - 1)
        defineConstant("EXPECTED_SFS", tallies/sum(tallies))
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", N)
    }),

    slim_block(20 * N, early(), {
        g1.setMutationFractions(c(m1, m2), c(1, 1e-06))
    }),

    slim_block(25 * N, early(), {
        g1.setMutationFractions(m1, 1)
    }),

    slim_block(1, (35 * N), late(), {
        updatePlot()
    }),

    slim_function("void", name = "updatePlot", return_type = "void", body = {
        if (exists("slimgui")) {
            sfs_all = calcSFS(BINCOUNT)
            sfs_m2 = calcSFS(BINCOUNT, muts = sim.mutationsOfType(m2))
            x = seq(from = asFloat(0), to = asFloat(1), length = BINCOUNT + 1) + 0.5/BINCOUNT
            x = x[0:(length(x) - 2)]
            plot = slimgui.createPlot("Site Frequency Spectrum", xrange = c(0, 1), yrange = c(0, 1), xlab = "Mutation frequency", ylab = "Density (sqrt-transformed)")
            plot.lines(x = x, y = sqrt(sfs_all), color = "black", lwd = 3)
            plot.lines(x = x, y = sqrt(EXPECTED_SFS), color = "chartreuse2", lwd = 2)
            plot.lines(x = x, y = sqrt(sfs_m2), color = "red", lwd = 1)
            plot.addLegend("topRight")
            plot.legendLineEntry("observed", color = "black", lwd = 3)
            plot.legendLineEntry("expected", color = "chartreuse2", lwd = 2)
            plot.legendLineEntry("m2 (sweeps)", color = "red", lwd = 2)
        }
    })
)

attr(recipe_9_12_script, "original_slim") <- slimr::slim_get_recipe("9.12")
