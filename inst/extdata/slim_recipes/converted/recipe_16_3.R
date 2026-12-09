## SLiM 6.0 recipe 16.3: Modeling clonal haploid bacteria with horizontal gene transfer
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_3_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 100000)
        defineConstant("L", 100000)
        defineConstant("H", 0.001)
        initializeMutationType("m1", asFloat(1), "f", asFloat(0))
        initializeMutationType("m2", asFloat(1), "f", 0.1)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeChromosome(1, L, type = "H")
        initializeGenomicElement(g1)
        initializeMutationRate(0)
        initializeRecombinationRate(0)
    }),

    slim_block(reproduction(), {
        if (runif(1) < H) {
            HGTsource = p1.sampleIndividuals(1, exclude = individual) %.% haplosomes
            do
            {
                breaks = rdunif(2, max = L - 1)
            }
            while (breaks[0] == breaks[1]) slimr_special__
            if (breaks[0] > breaks[1]) breaks = c(0, breaks[1], breaks[0])
            subpop.addRecombinant(individual.haplosomes, HGTsource, breaks, NULL, NULL, NULL, randomizeStrands = F)
        } else {
            subpop.addCloned(individual)
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 2)
        h = p1.individuals.haplosomes
        h[0] %.% addNewDrawnMutation(m2, asInteger(L * 0.25))
        h[1] %.% addNewDrawnMutation(m2, asInteger(L * 0.75))
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(late(), {
        muts = sim.mutations
        freqs = sim.mutationFrequencies(NULL, muts)
        if (all(freqs == asFloat(1))) {
            catn(sim.cycle + ": " + sum(freqs == asFloat(1)) + " fixed.")
            sim.simulationFinished()
        }
    }),

    slim_block(1000000, late(), {
        catn(sim.cycle + ": no result.")
    })
)

attr(recipe_16_3_script, "original_slim") <- slimr::slim_get_recipe("16.3")
