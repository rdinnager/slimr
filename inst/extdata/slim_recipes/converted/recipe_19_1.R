## SLiM 6.0 recipe 19.1: A simple neutral nucleotide-based model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_1_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 1000000)
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(1e-07))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(2000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_19_1_script, "original_slim") <- slimr::slim_get_recipe("19.1")
