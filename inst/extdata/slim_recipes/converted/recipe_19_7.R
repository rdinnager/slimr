## SLiM 6.0 recipe 19.7: Using standard SLiM fitness effects with nucleotides (modeling synonymous sites)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_7_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(300000))
        mm = mmJukesCantor(2.5e-08)
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeMutationTypeNuc("m2", 0.1, "g", -0.03, 0.2)
        initializeGenomicElementType("g1", c(m1, m2), c(3, 3), mm)
        initializeGenomicElementType("g2", c(m1, m2), c(5, 1), mm)
        initializeRecombinationRate(1e-08)
        types = rep(c(g1, g2), 100000)
        starts = repEach(seqLen(100000) * 3, 2) + rep(c(0, 2), 100000)
        ends = starts + rep(c(1, 0), 100000)
        initializeGenomicElement(types, starts, ends)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1000000, late(), {
        sub = sim.substitutions
        pos3 = (sub.position%%3 == 2)
        pos12 = !pos3
        catn(size(sub) + " substitutions occurred.")
        catn(mean(sub.mutationType == m1) * 100 + "%% are neutral.")
        catn(mean(sub.mutationType == m2) * 100 + "%% are non-neutral.")
        catn()
        catn(size(sub[pos12]) + " substitutions are at position 1 or 2.")
        catn(mean(sub[pos12] %.% mutationType == m1) * 100 + "%% are neutral.")
        catn(mean(sub[pos12] %.% mutationType == m2) * 100 + "%% are non-neutral.")
        catn()
        catn(size(sub[pos3]) + " substitutions are at position 3.")
        catn(mean(sub[pos3] %.% mutationType == m1) * 100 + "%% are neutral.")
        catn(mean(sub[pos3] %.% mutationType == m2) * 100 + "%% are non-neutral.")
        catn()
    })
)

attr(recipe_19_7_script, "original_slim") <- slimr::slim_get_recipe("19.7")
