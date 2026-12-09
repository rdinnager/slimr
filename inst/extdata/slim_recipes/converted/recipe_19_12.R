## SLiM 6.0 recipe 19.12: Reading VCF files to create nucleotide-based SNPs
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_12_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMOptions(nucleotideBased = T)
        length = initializeAncestralNucleotides("hs37d5_chr22_patched.fa")
        defineConstant("L", length)
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeMutationTypeNuc("m2", 0.5, "f", asFloat(0))
        m2.color = "red"
        m2.convertToSubstitution = F
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(asFloat(0)))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 99)
        p1.haplosomes.readHaplosomesFromVCF("chr22_filtered.recode.vcf", m1)
        p1.setSubpopulationSize(1000)
    }),

    slim_block(5, late(), {
        mut = sample(sim.mutations, 1)
        mut.setMutationType(m2)
        mut.setEffectSizeForTrait(NULL, 0.5)
    }),

    slim_block(1, 2000, late(), {
        mut = sim.mutationsOfType(m2)
        if (mut.size()) {
            f = sim.mutationFrequencies(p1, mut)
            catn(sim.cycle + ": " + sim.mutations.size() + ", f = " + f)
            if (f == asFloat(1)) {
                catn("\nFIXED in cycle " + sim.cycle)
                catn(sim.substitutions.size() + " substitutions.")
                catn(paste(sim.substitutions.nucleotide))
                sim.simulationFinished()
            }
        } else {
            catn(sim.cycle + ": " + sim.mutations.size())
        }
    })
)

attr(recipe_19_12_script, "original_slim") <- slimr::slim_get_recipe("19.12")
