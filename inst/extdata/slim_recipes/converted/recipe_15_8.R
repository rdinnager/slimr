## SLiM 6.0 recipe 15.8: Evolutionary rescue after environmental change
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_8_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 500)
        defineConstant("opt1", asFloat(0))
        defineConstant("opt2", asFloat(10))
        defineConstant("Tdelta", 10000)
        initializeTrait("rescue", "additive")
        initializeMutationType("m1", NAN, "n", asFloat(0), asFloat(1)) %.% convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        subpop.addCrossed(individual, subpop.sampleIndividuals(1))
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(early(), {
        sim.demandPhenotype(NULL, NULL)
        inds = sim.subpopulations.individuals
        phenotypes = inds.rescue
        optimum = (sim.cycle < Tdelta) %?% opt1 %else% opt2
        deviations = optimum - phenotypes
        fitnessFunctionMax = dnorm(asFloat(0), asFloat(0), asFloat(5))
        adaptation = dnorm(deviations, asFloat(0), asFloat(5))/fitnessFunctionMax
        inds.fitnessScaling = 0.1 + adaptation * 0.9
        p1.fitnessScaling = min(K/p1.individualCount, 1.5)
    }),

    slim_block(late(), {
        if (p1.individualCount == 0) {
            catn("Extinction in cycle " + sim.cycle + ".")
            sim.simulationFinished()
        } else {
            phenotypes = p1.individuals.rescue
            cat(sim.cycle + ": " + p1.individualCount + " individuals")
            cat(", phenotype mean " + mean(phenotypes))
            if (size(phenotypes) > 1) cat(" (sd " + sd(phenotypes) + ")")
            catn()
        }
    }),

    slim_block(20000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_15_8_script, "original_slim") <- slimr::slim_get_recipe("15.8")
