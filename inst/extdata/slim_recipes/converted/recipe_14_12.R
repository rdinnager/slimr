## SLiM 6.0 recipe 14.12: Visualizing ancestry and admixture with mutation() callbacks
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_12_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-08)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.color = "yellow"
        m1.colorSubstitution = "yellow"
        initializeMutationType("m2", 0.5, "f", 0.1)
        m2.color = "red"
        m2.colorSubstitution = "red"
        initializeMutationType("m3", 0.5, "f", asFloat(0))
        m3.color = "blue"
        m3.colorSubstitution = "blue"
        initializeMutationType("m4", 0.5, "f", 0.1)
        m4.color = "green"
        m4.colorSubstitution = "green"
        initializeGenomicElementType("g1", c(m1, m2), c(1, 1e-04))
        initializeGenomicElement(g1, 0, 9999999)
        initializeRecombinationRate(1e-07)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
        sim.addSubpop("p2", 1000)
    }),

    slim_block(mutation(m1, p2), {
        mut.setMutationType(m3)
        return(T)
    }),

    slim_block(mutation(m2, p2), {
        mut.setMutationType(m4)
        return(T)
    }),

    slim_block(10000, early(), {
        sim.chromosome.setMutationRate(asFloat(0))
        p1.setMigrationRates(p2, 0.01)
        p2.setMigrationRates(p1, 0.01)
    }),

    slim_block(15000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_14_12_script, "original_slim") <- slimr::slim_get_recipe("14.12")
