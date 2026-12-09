## SLiM 6.0 recipe 13.16: Using a mutation() callback to customize mutation generation in a biallelic model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_16_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 200)
        defineConstant("A", 0.01)
        initializeTrait("trait", "a", baselineOffset = -A * L * 2, individualOffsetSD = asFloat(1), substitutionAccumulation = F)
        initializeMutationType("m1", NAN, "f", 2 * A)
        m1.convertToSubstitution = F
        m1.mutationStackPolicy = "l"
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeMutationRate(1e-05)
        initializeRecombinationRate(0.5)
    }),

    slim_block(mutation(m1), {
        if (size(originalMuts)) return(NULL)
        return(MUTS[mut.position])
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 5000)
        canonical_muts = sim.chromosome.createMutation(m1, seqLen(L))
        defineConstant("MUTS", canonical_muts)
        for (h in p1.individuals.haplosomes) h.addMutations(MUTS[runif(L) < 0.5])
    }),

    slim_block(1, 1000, late(), {
        sim.demandPhenotype(NULL, "trait")
        inds = p1.individuals
        inds.fitnessScaling = dnorm(inds.trait, asFloat(2), asFloat(1))
        catn(community.tick + " : " + mean(inds.trait))
    })
)

attr(recipe_13_16_script, "original_slim") <- slimr::slim_get_recipe("13.16")
