## SLiM 6.0 recipe 15.4: Monogamous mating and variation in litter size
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_4_script <- slim_script(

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
        parents = sample(p1.individuals, p1.individualCount)
        for (i in seq(0, p1.individualCount - 2, by = 2)) {
            parent1 = parents[i]
            parent2 = parents[i + 1]
            p1.addCrossed(parent1, parent2, count = rpois(1, 2.7))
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

attr(recipe_15_4_script, "original_slim") <- slimr::slim_get_recipe("15.4")
