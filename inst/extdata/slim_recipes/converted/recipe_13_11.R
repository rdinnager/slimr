## SLiM 6.0 recipe 13.11: Mixing additive and multiplicative traits
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_11_script <- slim_script(

    slim_block(initialize(), {
        initializeTrait("popgen", "multiplicative", directFitnessEffect = T)
        initializeTrait("quantgen", "additive", directFitnessEffect = F)
        initializeMutationType("m1", NAN, "f", asFloat(0))
        initializeMutationType("m2", NAN, "n", asFloat(0), 0.02)
        initializeMutationType("m3", 0.4, "e", 0.1)
        initializeMutationType("m4", 0.1, "g", -0.01, 0.2)
        m2.setEffectSizeDistributionForTrait("popgen", "f", asFloat(0))
        c(m3, m4) %.% setEffectSizeDistributionForTrait("quantgen", "f", asFloat(0))
        initializeGenomicElementType("g1", 1:4, c(asFloat(1), 0.001, 1e-04, 0.1))
        initializeChromosome(1, 1000000)
        initializeGenomicElement(g1)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        c(m1, m2, m3, m4) %.% color = c("yellow", "cornflowerblue", "chartreuse3", "red")
        c(m1, m2, m3, m4) %.% colorSubstitution = c(m1, m2, m3, m4) %.% color
        sim.chromosome.colorSubstitution = ""
        log = community.createLogFile(writeTempFile("pheno", ".csv", ""), append = T)
        log.addTick()
        log.addCustomColumn("quantgen", "mean(p1.individuals.quantgen);")
        defineConstant("LOG", log)
    }),

    slim_block(1, 10000, late(), {
        sim.demandPhenotype(NULL, "quantgen")
        inds = sim.subpopulations.individuals
        effects = 0.1 + dnorm(inds.quantgen, asFloat(1), 0.5)
        inds.fitnessScaling = effects
        LOG.logRow()
        if (exists("slimgui")) {
            ticks = slimgui.logFileData(LOG, "tick")
            pheno = slimgui.logFileData(LOG, "quantgen")
            plot = slimgui.createPlot("Pheno", xrange = c(1, self.end), yrange = c(asFloat(0), asFloat(1)), xlab = "tick", ylab = "phenotype", width = 800, height = 300)
            plot.lines(ticks, pheno, color = "black", lwd = asFloat(2))
            del = sim.substitutionsOfType(m4)
            y1 = runif(length(del), max = 0.9)
            y2 = y1 + 0.1
            plot.rects(del.originTick, y1, del.fixationTick, y2, color = "red", border = "none", alpha = 0.1)
            ben = sim.substitutionsOfType(m3)
            y1 = runif(length(ben), max = 0.9)
            y2 = y1 + 0.1
            plot.rects(ben.originTick, y1, ben.fixationTick, y2, color = "chartreuse3", border = "none", alpha = 0.2)
            quant = sim.substitutionsOfType(m2)
            plot.abline(v = quant.fixationTick, color = "cornflowerblue")
            plot.addLegend("topLeft")
            plot.legendLineEntry("phenotype", "black", lwd = asFloat(2))
            plot.legendSwatchEntry("beneficial", rgb2color(c(0.86, 0.96, 0.78)))
            plot.legendSwatchEntry("deleterious", rgb2color(c(asFloat(1), 0.89, 0.89)))
            plot.legendLineEntry("QTL fixation", "cornflowerblue")
        }
    })
)

attr(recipe_13_11_script, "original_slim") <- slimr::slim_get_recipe("13.11")
