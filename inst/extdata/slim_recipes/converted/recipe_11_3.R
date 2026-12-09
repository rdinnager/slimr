## SLiM 6.0 recipe 11.3: Gametophytic self-incompatibility
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_11_3_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElementType("g2", m2, asFloat(1))
        initializeGenomicElement(g1, 0, 20000)
        initializeGenomicElement(g2, 20001, 21000)
        initializeGenomicElement(g1, 21001, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(10000, late(), {
        cat("m1 mutation count: " + sim.countOfMutationsOfType(m1) + "\n")
        cat("m2 mutation count: " + sim.countOfMutationsOfType(m2) + "\n")
    }),

    slim_block(modifyChild(p1), {
        pollenSMuts = child.haploidGenome2.mutationsOfType(m2)
        styleSMuts1 = parent1.haploidGenome1.mutationsOfType(m2)
        styleSMuts2 = parent1.haploidGenome2.mutationsOfType(m2)
        if (identical(pollenSMuts, styleSMuts1)) if (runif(1) < 0.99) return(F)
        if (identical(pollenSMuts, styleSMuts2)) if (runif(1) < 0.99) return(F)
        return(T)
    })
)

attr(recipe_11_3_script, "original_slim") <- slimr::slim_get_recipe("11.3")
