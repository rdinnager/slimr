## SLiM 6.0 recipe 13.14: A sexually dimorphic quantitative trait (differential selection)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_14_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("OPT1_M", asFloat(11))
        defineConstant("OPT1_F", 4.5)
        defineConstant("OPT2_M", asFloat(12))
        defineConstant("OPT2_F", asFloat(2))
        defineConstant("SIGMA_S", 0.5)
        defineConstant("SSSCALE", 0.5)
        defineConstant("T_SHIFT", 5000)
        defineConstant("T_END", 30000)
        initializeSex()
        initializeTrait("unbiased", "a", c(asFloat(8), asFloat(3)), individualOffsetSD = asFloat(2))
        initializeTrait("sexBiased", "a", asFloat(3), individualOffsetSD = asFloat(2))
        initializeMutationType("m1", NAN)
        initializeMutationType("m2", NAN)
        m1.setEffectSizeDistributionForTrait("unbiased", "n", asFloat(0), 0.05)
        m2.setEffectSizeDistributionForTrait("sexBiased", "n", asFloat(0), 0.05)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), asFloat(1)))
        initializeGenomicElement(g1, 0, 100000 - 1)
        initializeRecombinationRate(1e-08)
        initializeMutationRate(1e-07)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 1000)
        defineConstant("LOG", community.createLogFile("log.csv"))
        LOG.addTick()
        LOG.addSuppliedColumn("unbiased")
        LOG.addSuppliedColumn("sexBiased")
        LOG.addSuppliedColumn("sizeM")
        LOG.addSuppliedColumn("sizeF")
    }),

    slim_block(late(), {
        OPT_M = (community.tick < T_SHIFT) %?% OPT1_M %else% OPT2_M
        OPT_F = (community.tick < T_SHIFT) %?% OPT1_F %else% OPT2_F
        sim.demandPhenotype(NULL, NULL)
        males = sim.subpopulations.subsetIndividuals(sex = "M")
        sizeM = males.unbiased + males.sexBiased
        males.fitnessScaling = dnorm(sizeM, OPT_M, SIGMA_S)
        females = sim.subpopulations.subsetIndividuals(sex = "F")
        sizeF = females.unbiased + SSSCALE * females.sexBiased
        females.fitnessScaling = dnorm(sizeF, OPT_F, SIGMA_S)
        if (exists("slimgui") & (community.tick%%10 == 0)) {
            inds = sim.subpopulations.individuals
            LOG.setSuppliedValue("unbiased", mean(inds.unbiased))
            LOG.setSuppliedValue("sexBiased", mean(inds.sexBiased))
            LOG.setSuppliedValue("sizeM", mean(sizeM))
            LOG.setSuppliedValue("sizeF", mean(sizeF))
            LOG.logRow()
            plot = slimgui.createPlot("trait evolution", xrange = c(1, T_END), yrange = c(0, 15), xlab = "tick", ylab = "mean value", width = 800, height = 300)
            plot.abline(v = T_SHIFT, color = "black")
            plot.lines(c(1, T_SHIFT), c(OPT1_M, OPT1_M), "lightskyblue")
            plot.lines(c(T_SHIFT, T_END), c(OPT2_M, OPT2_M), "lightskyblue")
            plot.lines(c(1, T_SHIFT), c(OPT1_F, OPT1_F), "lightpink")
            plot.lines(c(T_SHIFT, T_END), c(OPT2_F, OPT2_F), "lightpink")
            t = slimgui.logFileData(LOG, "tick")
            plot.lines(t, slimgui.logFileData(LOG, "unbiased"), "chartreuse3", lwd = asFloat(2))
            plot.lines(t, slimgui.logFileData(LOG, "sexBiased"), "goldenrod1", lwd = asFloat(2))
            plot.lines(t, slimgui.logFileData(LOG, "sizeM"), "cornflowerblue", lwd = asFloat(2))
            plot.lines(t, slimgui.logFileData(LOG, "sizeF"), "indianred1", lwd = asFloat(2))
            plot.addLegend("topLeft")
            plot.legendLineEntry("optimum (M)", "lightskyblue")
            plot.legendLineEntry("optimum (F)", "lightpink")
            plot.legendLineEntry("unbiased", "chartreuse3", lwd = asFloat(2))
            plot.legendLineEntry("sexBiased", "goldenrod1", lwd = asFloat(2))
            plot.legendLineEntry("sizeM", "cornflowerblue", lwd = asFloat(2))
            plot.legendLineEntry("sizeF", "indianred1", lwd = asFloat(2))
        }
    }),

    slim_block(T_END, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_13_14_script, "original_slim") <- slimr::slim_get_recipe("13.14")
