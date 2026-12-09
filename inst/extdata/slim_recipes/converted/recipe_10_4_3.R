## SLiM 6.0 recipe 10.4.3: Fitness as a function of population composition, Kin selection and the green-beard effect
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_10_4_3_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        m2.convertToSubstitution = F
        m2.color = "red"
        initializeGenomicElementType("g1", m1, 1)
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1, late(), {
        target = sample(p1.haplosomes, 100)
        target.addNewDrawnMutation(m2, 10000)
    }),

    slim_block(1, Inf, late(), {
        p1.individuals.tag = 0
        for (rep in 1:50) {
            individuals = sample(p1.individuals, 2)
            i0 = individuals[0]
            i1 = individuals[1]
            i0greenbeards = i0.countOfMutationsOfType(m2)
            i1greenbeards = i1.countOfMutationsOfType(m2)
            if (i0greenbeards & i1greenbeards) {
                alleleSum = i0greenbeards + i1greenbeards
                i0.tag = i0.tag - alleleSum
                i1.tag = i1.tag + alleleSum * 2
            }
        }
    }),

    slim_block(mutationEffect(m2), {
        return(asFloat(1) + individual.tag/10)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_10_4_3_script, "original_slim") <- slimr::slim_get_recipe("10.4.3")
