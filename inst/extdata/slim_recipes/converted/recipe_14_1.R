## SLiM 6.0 recipe 14.1: Relatedness, inbreeding, and heterozygosity
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_1_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMOptions(keepPedigrees = T)
        initializeMutationRate(1e-05)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-07)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 100)
    }),

    slim_block(mateChoice(), {
        return(weights * (individual.relatedness(sourceSubpop.individuals) + 0.01))
    }),

    slim_block(1000, late(), {
        heterozygosity = calcHeterozygosity(p1.haplosomes)
        cat("Mean heterozygosity = " + heterozygosity + "\n")
    })
)

attr(recipe_14_1_script, "original_slim") <- slimr::slim_get_recipe("14.1")
