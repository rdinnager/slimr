## SLiM 6.0 recipe 18.3: Simulation conditional upon fixation of a sweep, preserving ancestry II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_3_II_script <- slim_script(

    slim_block(initialize(), {
        initializeTreeSeq()
        initializeMutationRate(1e-08)
        initializeMutationType("m2", 0.5, "g", -0.01, asFloat(1))
        initializeMutationType("m3", asFloat(1), "f", 0.05)
        initializeGenomicElementType("g1", m2, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        defineConstant("simID", getSeed())
        sim.addSubpop("p1", 500)
    }),

    slim_block(1000, late(), {
        inds = sim.subpopulations.individuals
        inds.setValuesVectorized("X", rdunif(size(inds), 0, 100000))
        inds = sortBy(sim.subpopulations.individuals, "pedigreeID")
        metadataDict = Dictionary("X", inds.getValue("X"), "ids", inds.pedigreeID)
        catn("\nSAVED VALUES:")
        print(inds.getValue("X"))
        target = sample(p1.haplosomes, 1)
        target.addNewDrawnMutation(m3, 10000)
        defineConstant("PATH", tempdir() + "slim_" + simID + ".trees")
        sim.treeSeqOutput(PATH, metadata = metadataDict)
    }),

    slim_block(1000, 100000, late(), {
        if (sim.countOfMutationsOfType(m3) == 0) {
            if (sum(sim.substitutions.mutationType == m3) == 1) {
                cat(simID + ": FIXED\n")
                sim.treeSeqOutput("slim_" + simID + "_FIXED.trees")
                sim.simulationFinished()
            } else {
                cat(simID + ": LOST - RESTARTING\n")
                sim.readFromPopulationFile(PATH)
                inds = sortBy(sim.subpopulations.individuals, "pedigreeID")
                inds.setValuesVectorized("X", treeSeqMetadata(PATH) %.% getValue("X"))
                catn("\nRESTORED VALUES:")
                print(inds.getValue("X"))
            }
        }
    })
)

attr(recipe_18_3_II_script, "original_slim") <- slimr::slim_get_recipe("18.3_II")
