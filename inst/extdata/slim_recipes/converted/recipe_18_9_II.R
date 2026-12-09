## SLiM 6.0 recipe 18.9: Starting a sexual nonWF model with a coalescent history II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_9_II_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeTreeSeq()
        initializeSex()
        initializeMutationRate(0)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.1)
        m2.convertToSubstitution = T
        initializeGenomicElementType("g1", m2, asFloat(1))
        initializeGenomicElement(g1, 0, 100000000 - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(NULL, "F"), {
        subpop.addCrossed(individual, subpop.sampleIndividuals(1, sex = "M"))
    }),

    slim_block(1, early(), {
        sim.readFromPopulationFile("coalsex.trees")
    }),

    slim_block(early(), {
        p0.fitnessScaling = 5000/p0.individualCount
    }),

    slim_block(1, Inf, late(), {
        if (sim.mutationsOfType(m2) %.% size() == 0) {
            print(sim.substitutions.size() %?% "FIXED" %else% "LOST")
            sim.treeSeqOutput("coalsex_II.trees")
            sim.simulationFinished()
        }
    }),

    slim_block(2000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_18_9_II_script, "original_slim") <- slimr::slim_get_recipe("18.9_II")
