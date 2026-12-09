## SLiM 6.0 recipe 19.14: Modeling identity by state (IBS) in a nucleotide-based model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_14_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 1000000)
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = F
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(1e-07/3))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
        defineConstant("MUTS", Dictionary())
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(mutation(), {
        pos = mut.position
        if (mut.nucleotide == sim.chromosomes.ancestralNucleotides(pos, pos)) return(NULL)
        key = mut.nucleotide + pos
        m = MUTS.getValue(key)
        if (isNULL(m)) {
            MUTS.setValue(key, mut)
            return(T)
        }
        return(m)
    }),

    slim_block(20000, late(), {
        for (pos in unique(sim.mutations.position, preserveOrder = F)) {
            muts = sim.subsetMutations(position = pos)
            nucs = muts.nucleotide
            ancestral = sim.chromosomes.ancestralNucleotides(pos, pos)
            dups = (size(nucs) != size(unique(nucs)))
            backs = any(nucs == ancestral)
            if (dups | backs) {
                cat(pos + " : (" + ancestral + ") " + paste(nucs))
                if (dups) cat("     DUPLICATES!")
                if (backs) cat("     BACK-MUTATION!")
                catn()
            }
        }
    })
)

attr(recipe_19_14_script, "original_slim") <- slimr::slim_get_recipe("19.14")
