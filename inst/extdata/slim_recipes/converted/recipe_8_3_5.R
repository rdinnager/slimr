## SLiM 6.0 recipe 8.3.5: Modeling the full human genome
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_3_5_script <- slim_script(

    slim_block(initialize(), {
        initializeSex()
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        ids = 1:24
        symbols = c(1:22, "X", "Y")
        lengths = c(248956422, 242193529, 198295559, 190214555, 181538259, 170805979, 159345973, 145138636, 138394717, 133797422, 135086622, 133275309, 114364328, 107043718, 101991189, 90338345, 83257441, 80373285, 58617616, 64444167, 46709983, 50818468, 156040895, 57227415)
        types = c(rep("A", 22), "X", "Y")
        for (id in slimr_zip(ids, symbol = symbols, length = lengths, type = types)) {
            initializeChromosome(id, length, type, symbol)
            initializeMutationRate(1e-07)
            initializeRecombinationRate(1e-08)
            initializeGenomicElement(g1)
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 100)
    }),

    slim_block(1000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_8_3_5_script, "original_slim") <- slimr::slim_get_recipe("8.3.5")
