## SLiM 6.0 recipe 19.4: Back-mutations, independent mutational lineages, and VCF output
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_4_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 10)
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(2.5e-05))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(5000, late(), {
        g = p1.sampleIndividuals(5) %.% haplosomes
        g.outputHaplosomesToVCF(simplifyNucleotides = F)
        g.outputHaplosomesToVCF(simplifyNucleotides = T)
    })
)

attr(recipe_19_4_script, "original_slim") <- slimr::slim_get_recipe("19.4")
