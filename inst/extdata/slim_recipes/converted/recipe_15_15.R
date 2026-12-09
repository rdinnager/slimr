## SLiM 6.0 recipe 15.15: Trait-based competition and assortative mating
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_15_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("K", 450)
        defineConstant("FECUN", 0.2)
        defineConstant("OPT", asFloat(0))
        defineConstant("SIGMA_C", 0.5)
        defineConstant("SIGMA_S", asFloat(1))
        defineConstant("SIGMA_M", 0.1)
        defineConstant("NORM_C", dnorm(asFloat(0), mean = 0, sd = SIGMA_C))
        defineConstant("NORM_S", dnorm(asFloat(0), mean = 0, sd = SIGMA_S))
        defineConstant("MAXGEN", 4000)
        initializeSLiMModelType("nonWF")
        initializeTrait("quant", "a")
        initializeMutationType("m2", NAN, "n", asFloat(0), 0.01)
        m2.convertToSubstitution = T
        initializeGenomicElementType("g1", m2, asFloat(1))
        initializeGenomicElement(g1, 0, 1000000000 - 1)
        initializeMutationRate(1e-10)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(first(), {
        sim.demandPhenotype(NULL, "quant")
    }),

    slim_block(reproduction(), {
        inds = p1.individuals
        litterSizes = rpois(size(inds), FECUN)
        first_parents = inds[litterSizes > 0]
        litterSizes = litterSizes[litterSizes > 0]
        for (first_parent in slimr_zip(first_parents, litterSize = litterSizes)) {
            candidates = p1.subsetIndividuals(exclude = first_parent)
            weights = dnorm(candidates.quant, first_parent.quant, SIGMA_M)
            mate = sample(candidates, 1, weights = weights)
            p1.addCrossed(first_parent, mate, count = litterSize)
        }
        self.active = 0
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", K)
        defineConstant("LOG", community.createLogFile("log.csv"))
        LOG.addTick()
        LOG.addPopulationSize()
        LOG.addMeanSDColumns("quant", "p1.individuals.quant;")
        plot = slimgui.createPlot("phenotype distribution ~ tick", xrange = c(1, MAXGEN), yrange = c(-1.5, 1.5), xlab = "tick", ylab = "phenotype", width = 600, height = 150)
    }),

    slim_block(1, Inf, early(), {
        inds = sim.subpopulations.individuals
        sim.demandPhenotype(NULL, "quant")
        phenos = inds.quant
        c = sapply(inds, "sum(dnorm(phenos, applyValue.quant, SIGMA_C)) / NORM_C;")
        competition_F = K/c
        stab_sel_F = dnorm(phenos, OPT, SIGMA_S)/NORM_S
        inds.fitnessScaling = pmax(asFloat(0), competition_F * stab_sel_F)
    }),

    slim_block(1, MAXGEN, late(), {
        if (p1.individualCount == 0) community.simulationFinished()
        if (community.tick%%5 != 0) return
        sim.demandPhenotype(NULL, "quant")
        LOG.logRow()
        if (exists("slimgui")) {
            tick = slimgui.logFileData(LOG, "tick")
            n = slimgui.logFileData(LOG, "num_individuals")
            mean = slimgui.logFileData(LOG, "quant_mean")
            sd = slimgui.logFileData(LOG, "quant_sd")
            plot = slimgui.createPlot("phenotype ~ tick", xrange = c(1, MAXGEN), yrange = c(-1.5, 1.5), xlab = "tick", ylab = "phenotype", width = 600, height = 150)
            plot.lines(x = tick, y = mean, color = "red", lwd = asFloat(2))
            plot.lines(x = tick, y = mean + sd * 2, color = "lightpink", lwd = asFloat(1))
            plot.lines(x = tick, y = mean - sd * 2, color = "lightpink", lwd = asFloat(1))
            plot = slimgui.createPlot("N ~ tick", xrange = c(1, MAXGEN), yrange = c(400, 1000), xlab = "tick", ylab = "N", width = 600, height = 150)
            plot.lines(x = tick, y = n, color = "red", lwd = asFloat(2))
            if (community.tick%%20 == 0) {
                plot = slimgui.plotWithTitle("phenotype distribution ~ tick")
                plot.points(x = rep(community.tick, p1.individualCount), y = p1.individuals.quant, size = 0.1, alpha = 0.1)
            }
        }
    })
)

attr(recipe_15_15_script, "original_slim") <- slimr::slim_get_recipe("15.15")
