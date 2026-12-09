## SLiM 6.0 recipe 16.7: Tracking separate sexes in script, nonWF style
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_7_script <- slim_script(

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
        if (individual.tagL0 == F) {
            if (runif(1) < 0.7) {
                mate = subpop.sampleIndividuals(1, tagL0 = T)
                offspring = subpop.addCrossed(individual, mate)
                offspring.tagL0 = (runif(1) <= 0.5)
            } else {
                offspring = subpop.addSelfed(individual)
                offspring.tagL0 = F
            }
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", K)
        p1.individuals.tagL0 = (runif(p1.individualCount) <= 0.5)
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(1, 2000, late(), {
        ratio = mean(p1.individuals.tagL0)
        catn(sim.cycle + ": " + ratio)
    })
)

attr(recipe_16_7_script, "original_slim") <- slimr::slim_get_recipe("16.7")
