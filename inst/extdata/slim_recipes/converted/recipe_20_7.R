## SLiM 6.0 recipe 20.7: A coevolutionary host-parasite matching-allele model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_20_7_script <- slim_script(

    slim_block(all = initialize(), {
        defineConstant("L", 1)
    }),

    slim_block(host = initialize(), {
        initializeSpecies(avatar = "🦌")
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(0.001))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(parasite = initialize(), {
        initializeSpecies(avatar = "🐛")
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m2", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g2", m2, asFloat(1), mmJukesCantor(0.001))
        initializeGenomicElement(g2, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_function("o<Species>$ species", "s$ nuc", name = "nucleotideFreq", return_type = "float$", body = {
        nucs = species.subpopulations.individuals.haplosomes.nucleotides()
        return(mean(nucs == nuc))
    }),

    slim_block(1, early(), {
        host.addSubpop("p0", 1000)
        parasite.addSubpop("p1", 1000)
        log = community.createLogFile("host-parasite log.txt", logInterval = 1)
        log.addTick()
        log.addCustomColumn("hA", "nucleotideFreq(host, 'A');")
        log.addCustomColumn("hC", "nucleotideFreq(host, 'C');")
        log.addCustomColumn("hG", "nucleotideFreq(host, 'G');")
        log.addCustomColumn("hT", "nucleotideFreq(host, 'T');")
        log.addCustomColumn("pA", "nucleotideFreq(parasite, 'A');")
        log.addCustomColumn("pC", "nucleotideFreq(parasite, 'C');")
        log.addCustomColumn("pG", "nucleotideFreq(parasite, 'G');")
        log.addCustomColumn("pT", "nucleotideFreq(parasite, 'T');")
    }),

    slim_block(late(), {
        parasites = p1.individuals
        chosen_hosts = sample(p0.individuals, size(parasites), replace = T)
        for (p in slimr_zip(parasites, h = chosen_hosts)) {
            all_nucleotides = c(p, h) %.% haplosomes.nucleotides()
            if (size(unique(all_nucleotides, preserveOrder = F)) == 1) {
                p.fitnessScaling = 1.5 * p.fitnessScaling
                h.fitnessScaling = 0.5 * h.fitnessScaling
            }
        }
    }),

    slim_block(2000, late(), {
        
    })
)

attr(recipe_20_7_script, "original_slim") <- slimr::slim_get_recipe("20.7")
