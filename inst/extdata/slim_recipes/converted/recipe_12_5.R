## SLiM 6.0 recipe 12.5: Tracking separate sexes in script
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_12_5_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        p1.individuals.tagL0 = repEach(c(F, T), 250)
    }),

    slim_block(modifyChild(), {
        if (parent1.tagL0 == parent2.tagL0) return(F)
        child.tagL0 = (runif(1) <= 0.5)
        return(T)
    }),

    slim_block(1, Inf, late(), {
        catn("Sex ratio (M:M+F): " + mean(p1.individuals.tagL0))
    }),

    slim_block(2000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_12_5_script, "original_slim") <- slimr::slim_get_recipe("12.5")
