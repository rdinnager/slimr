## SLiM 6.0 recipe 15.3: Handling all reproduction at once with big bang reproduction
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_3_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 500)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        for (s in sim.subpopulations) {
            for (ind in s.individuals) {
                s.addCrossed(ind, s.sampleIndividuals(1))
            }
        }
        self.active = 0
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(late(), {
        inds = p1.individuals
        catn(sim.cycle + ": " + size(inds) + " (" + max(inds.age) + ")")
    }),

    slim_block(2000, late(), {
        sim.outputFull(ages = T)
    })
)

attr(recipe_15_3_script, "original_slim") <- slimr::slim_get_recipe("15.3")
