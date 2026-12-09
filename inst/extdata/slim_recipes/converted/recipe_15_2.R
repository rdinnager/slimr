## SLiM 6.0 recipe 15.2: Age structure (a life table model)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_2_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 30)
        defineConstant("L", c(0.7, asFloat(0), asFloat(0), asFloat(0), 0.25, 0.5, 0.75, asFloat(1)))
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        if (individual.age > 2) {
            mate = subpop.sampleIndividuals(1, minAge = 3)
            subpop.addCrossed(individual, mate)
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
        p1.individuals.age = rdunif(10, min = 0, max = 7)
    }),

    slim_block(early(), {
        inds = p1.individuals
        ages = inds.age
        mortality = L[ages]
        survival = 1 - mortality
        inds.fitnessScaling = survival
        p1.fitnessScaling = K/(p1.individualCount * mean(survival))
    }),

    slim_block(late(), {
        catn(sim.cycle + ": " + paste(sort(p1.individuals.age)))
    }),

    slim_block(2000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_15_2_script, "original_slim") <- slimr::slim_get_recipe("15.2")
