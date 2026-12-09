## SLiM 6.0 recipe 18.4: Detecting the dip in diversity (analyzing tree heights in Python) I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_4_I_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("N", 10000)
        defineConstant("L", 100000000)
        defineConstant("L0", 200000)
        defineConstant("L1", 1000)
        initializeTreeSeq()
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08, L - 1)
        initializeMutationType("m2", 0.5, "g", -(5/N), asFloat(1))
        initializeGenomicElementType("g2", m2, asFloat(1))
        for (start in seq(from = L0, to = L - (L0 + L1), by = (L0 + L1))) initializeGenomicElement(g2, start, (start + L1) - 1)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", N)
    }),

    slim_block(10 * N, late(), {
        sim.treeSeqOutput("./diversity.trees")
    })
)

attr(recipe_18_4_I_script, "original_slim") <- slimr::slim_get_recipe("18.4_I")
