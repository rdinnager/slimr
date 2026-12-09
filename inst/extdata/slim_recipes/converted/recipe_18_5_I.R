## SLiM 6.0 recipe 18.5: Mapping admixture (analyzing ancestry in Python) I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_5_I_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 100000000)
        initializeTreeSeq()
        initializeMutationRate(0)
        initializeMutationType("m1", 0.5, "f", 0.1)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        sim.addSubpop("p2", 500)
        sim.treeSeqRememberIndividuals(sim.subpopulations.individuals)
        p1.haplosomes.addNewDrawnMutation(m1, asInteger(L * 0.2))
        p2.haplosomes.addNewDrawnMutation(m1, asInteger(L * 0.8))
        sim.addSubpop("p3", 1000)
        p3.setMigrationRates(c(p1, p2), c(0.5, 0.5))
    }),

    slim_block(2, late(), {
        p3.setMigrationRates(c(p1, p2), c(asFloat(0), asFloat(0)))
        p1.setSubpopulationSize(0)
        p2.setSubpopulationSize(0)
    }),

    slim_block(2, Inf, late(), {
        if (sim.mutationsOfType(m1) %.% size() == 0) {
            sim.treeSeqOutput("./admix.trees")
            sim.simulationFinished()
        }
    }),

    slim_block(10000, late(), {
        stop("Did not reach fixation of beneficial alleles.")
    })
)

attr(recipe_18_5_I_script, "original_slim") <- slimr::slim_get_recipe("18.5_I")
