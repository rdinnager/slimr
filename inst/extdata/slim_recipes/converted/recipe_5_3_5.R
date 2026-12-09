## SLiM 6.0 recipe 5.3.5: Migration and admixture, Reading a migration matrix from a file
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_3_5_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        for (i in 1:3) sim.addSubpop(i, 1000)
        subpops = sim.subpopulations
        lines = readFile(r_inline(system.file("extdata", "recipe_resources", "migration.csv", package = "slimr")))
        lines = lines[substr(lines, 0, 1) != "//"]
        for (line in lines) {
            fields = strsplit(line, ",")
            i = asInteger(fields[0])
            j = asInteger(fields[1])
            m = asFloat(fields[2])
            if (i != j) {
                p_i = subpops[subpops.id == i]
                p_j = subpops[subpops.id == j]
                p_j.setMigrationRates(p_i, m)
            }
        }
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_3_5_script, "original_slim") <- slimr::slim_get_recipe("5.3.5")
