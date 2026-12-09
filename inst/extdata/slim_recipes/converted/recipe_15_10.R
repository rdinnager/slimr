## SLiM 6.0 recipe 15.10: Recording a pedigree
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_10_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 10)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
        deleteFile("mating.txt")
        deleteFile("death.txt")
    }),

    slim_block(reproduction(), {
        mate = subpop.sampleIndividuals(1)
        child = subpop.addCrossed(individual, mate)
        child.tag = sim.tag
        sim.tag = sim.tag + 1
        line = paste(community.tick, individual.tag, mate.tag, child.tag)
        writeFile("mating.txt", line, append = T)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
        p1.individuals.tag = 1:10
        sim.tag = 11
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(survival(), {
        if (!surviving) {
            line = community.tick + " " + individual.tag
            writeFile("death.txt", line, append = T)
        }
        return(NULL)
    }),

    slim_block(100, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_15_10_script, "original_slim") <- slimr::slim_get_recipe("15.10")
