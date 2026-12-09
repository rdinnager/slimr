## SLiM 6.0 recipe 19.10: Varying the mutation rate along the chromosome in a nucleotide-based model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_10_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 100000)
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        m1.color = "black"
        initializeGenomicElementType("g1", m1, asFloat(1), mmKimura(1.8e-07, 6e-08))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
        ends = c(sort(sample(0:(L - 2), 99)), L - 1)
        multipliers = rlnorm(100, asFloat(0), 0.75)
        initializeHotspotMap(multipliers, ends)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(2000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_19_10_script, "original_slim") <- slimr::slim_get_recipe("19.10")
