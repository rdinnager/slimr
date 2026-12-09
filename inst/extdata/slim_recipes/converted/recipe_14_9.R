## SLiM 6.0 recipe 14.9: Modeling microsatellites
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_9_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 1000000)
        defineConstant("msatCount", 10)
        defineConstant("msatMu", 1e-04)
        defineConstant("msatUnique", T)
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        m2.convertToSubstitution = F
        m2.color = "#900090"
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        haplosomes = sim.subpopulations.haplosomes
        positions = rdunif(msatCount, 0, L - 1)
        repeats = rpois(msatCount, 20) + 5
        for (msatIndex in 0:(msatCount - 1)) {
            pos = positions[msatIndex]
            mut = haplosomes.addNewDrawnMutation(m2, pos)
            mut.tag = repeats[msatIndex]
        }
        defineConstant("msatPositions", positions)
    }),

    slim_block(modifyChild(), {
        for (haplosome in child.haplosomes) {
            mutCount = rpois(1, msatMu * msatCount)
            if (mutCount) {
                mutSites = sample(msatPositions, mutCount)
                msats = haplosome.mutationsOfType(m2)
                for (mutSite in mutSites) {
                    msat = msats[msats.position == mutSite]
                    repeats = msat.tag
                    repeats = repeats + (rdunif(1, 0, 1) * 2 - 1)
                    if (repeats < 5) next
                    if (msatUnique) {
                        all_msats = sim.mutationsOfType(m2)
                        msatsAtSite = all_msats[all_msats.position == mutSite]
                        matchingMut = msatsAtSite[msatsAtSite.tag == repeats]
                        if (matchingMut.size() == 1) {
                          haplosome.removeMutations(msat)
                          haplosome.addMutations(matchingMut)
                          next
                        }
                    }
                    haplosome.removeMutations(msat)
                    msat = haplosome.addNewDrawnMutation(m2, mutSite)
                    msat.tag = repeats
                }
            }
        }
        return(T)
    }),

    slim_block(10000, late(), {
        all_msats = sim.mutationsOfType(m2)
        for (pos in sort(msatPositions)) {
            catn("Microsatellite at " + pos + ":")
            msatsAtPos = all_msats[all_msats.position == pos]
            for (msat in sortBy(msatsAtPos, "tag")) catn("   variant with " + msat.tag + " repeats: " + sim.mutationFrequencies(NULL, msat))
        }
    })
)

attr(recipe_14_9_script, "original_slim") <- slimr::slim_get_recipe("14.9")
