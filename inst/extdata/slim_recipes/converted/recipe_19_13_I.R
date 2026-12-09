## SLiM 6.0 recipe 19.13: Tree-sequence recording and nucleotide-based models I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_13_I_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 100000)
        initializeSLiMOptions(nucleotideBased = T)
        initializeTreeSeq()
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(1e-06))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-06)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
    }),

    slim_block(1000, late(), {
        sim.treeSeqOutput("recipe_nucleotides.trees")
    })
)

attr(recipe_19_13_I_script, "original_slim") <- slimr::slim_get_recipe("19.13_I")
