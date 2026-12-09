## SLiM 6.0 recipe 19.6: A nucleotide-based model with introduced non-nucleotide-based mutations
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_6_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 100000)
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.1)
        m2.convertToSubstitution = F
        m2.color = "red"
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(1e-07))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        sample(p1.haplosomes, 10) %.% addNewDrawnMutation(m2, 20000)
    }),

    slim_block(2000, late(), {
        print(sim.mutationsOfType(m2))
    })
)

attr(recipe_19_6_script, "original_slim") <- slimr::slim_get_recipe("19.6")
