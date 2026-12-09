## SLiM 6.0 recipe 19.3: Sequence output from nucleotide-based models
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_3_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 10)
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(2.5e-05))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        c = sim.chromosomes
        catn("Ancestral: " + c.ancestralNucleotides())
        catn("Ancestral: " + paste(c.ancestralNucleotides(format = "char")))
        catn("Ancestral: " + paste(c.ancestralNucleotides(format = "integer")))
        catn("positions: " + paste(0:(L - 1)))
        catn()
        sim.addSubpop("p1", 500)
    }),

    slim_block(5000, late(), {
        catn("Fixed:     " + paste(sim.substitutions.nucleotide))
        catn("Fixed:     " + paste(sim.substitutions.nucleotideValue))
        catn("positions: " + paste(sim.substitutions.position))
        catn()
        c = sim.chromosomes
        catn("Ancestral: " + c.ancestralNucleotides())
        catn("Ancestral: " + paste(c.ancestralNucleotides(format = "char")))
        catn("Ancestral: " + paste(c.ancestralNucleotides(format = "integer")))
        catn("positions: " + paste(0:(L - 1)))
        catn()
        g = p1.haplosomes[0]
        catn("SNPs:      " + paste(g.mutations.nucleotide))
        catn("SNPs:      " + paste(g.mutations.nucleotideValue))
        catn("positions: " + paste(g.mutations.position))
        catn()
        catn("Derived:   " + g.nucleotides())
        catn("Derived:   " + paste(g.nucleotides(format = "char")))
        catn("Derived:   " + paste(g.nucleotides(format = "integer")))
        catn("positions: " + paste(0:(L - 1)))
    })
)

attr(recipe_19_3_script, "original_slim") <- slimr::slim_get_recipe("19.3")
