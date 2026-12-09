## SLiM 6.0 recipe 15.14: Logistic population growth with the Beverton-Holt model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_14_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("K", 50000)
        defineConstant("R", 1.1)
        defineConstant("M", K/(R - 1))
        initializeSLiMModelType("nonWF")
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 50)
        sim.addSubpop("p2", 50)
        sim.addSubpop("p3", 50)
        log = community.createLogFile("sim_log.txt", logInterval = 1)
        log.addCycle()
        log.addSubpopulationSize(p1)
        log.addSubpopulationSize(p2)
        log.addSubpopulationSize(p3)
    }),

    slim_block(reproduction(p1), {
        litterSize = rpois(1, R)
        for (i in seqLen(litterSize)) subpop.addCrossed(individual, subpop.sampleIndividuals(1))
    }),

    slim_block(reproduction(p2), {
        n_t = subpop.individualCount
        n_t_plus_1 = (R * n_t)/(1 + n_t/M)
        mean_litter_size = n_t_plus_1/n_t
        litterSize = rpois(1, mean_litter_size)
        for (i in seqLen(litterSize)) subpop.addCrossed(individual, subpop.sampleIndividuals(1))
    }),

    slim_block(reproduction(p3), {
        litterSize = rpois(1, R)
        for (i in seqLen(litterSize)) subpop.addCrossed(individual, subpop.sampleIndividuals(1))
    }),

    slim_block(early(), {
        inds = p1.individuals
        inds[inds.age > 0] %.% fitnessScaling = asFloat(0)
        n_t_plus_pt5 = sum(inds.age == 0)
        p1.fitnessScaling = K/n_t_plus_pt5
        inds = p2.individuals
        inds[inds.age > 0] %.% fitnessScaling = asFloat(0)
        inds = p3.individuals
        inds[inds.age > 0] %.% fitnessScaling = asFloat(0)
        n_t_plus_pt5 = sum(inds.age == 0)
        p3.fitnessScaling = 1/(1 + (n_t_plus_pt5/R)/M)
    }),

    slim_block(200, late(), {
        log = community.logFiles
        log.logRow()
        log.setLogInterval(NULL)
        if (exists("slimgui")) {
            cycle_data = slimgui.logFileData(log, "cycle")
            p1_data = slimgui.logFileData(log, "p1_num_individuals")
            p2_data = slimgui.logFileData(log, "p2_num_individuals")
            p3_data = slimgui.logFileData(log, "p3_num_individuals")
            plot = slimgui.createPlot("Population Growth", xlab = "Generation", ylab = "Population size", width = 500, height = 250)
            plot.abline(h = 50000, color = "#999999", lwd = asFloat(1))
            plot.lines(cycle_data, p1_data, "cornflowerblue", lwd = 2)
            plot.lines(cycle_data, p2_data, "red", lwd = 2)
            plot.lines(cycle_data, p3_data, "chartreuse3", lwd = 2)
            plot.addLegend("topLeft", inset = 0, labelSize = 13)
            plot.legendLineEntry("p1", "cornflowerblue", lwd = 2)
            plot.legendLineEntry("p2", "red", lwd = 2)
            plot.legendLineEntry("p3", "chartreuse3", lwd = 2)
            plot.write("Population Growth.pdf")
        }
    })
)

attr(recipe_15_14_script, "original_slim") <- slimr::slim_get_recipe("15.14")
