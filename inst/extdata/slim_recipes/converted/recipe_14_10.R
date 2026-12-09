## SLiM 6.0 recipe 14.10: Modeling transposable elements
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_10_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 1000000)
        defineConstant("teInitialCount", 100)
        defineConstant("teJumpP", 1e-04)
        defineConstant("teDisableP", 5e-05)
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        m2.convertToSubstitution = F
        m2.color = "#FF0000"
        initializeMutationType("m3", 0.5, "f", asFloat(0))
        m3.convertToSubstitution = F
        m3.color = "#700000"
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        sim.tag = 0
        haplosomes = sim.subpopulations.haplosomes
        positions = rdunif(teInitialCount, 0, L - 1)
        for (teIndex in 0:(teInitialCount - 1)) {
            pos = positions[teIndex]
            mut = haplosomes.addNewDrawnMutation(m2, pos)
            mut.tag = sim.tag
            sim.tag = sim.tag + 1
        }
    }),

    slim_block(modifyChild(), {
        for (haplosome in child.haplosomes) {
            tes = haplosome.mutationsOfType(m2)
            teCount = tes.size()
            mutatedCount = teCount %?% rpois(1, teCount * teDisableP) %else% 0
            if (mutatedCount) {
                mutatedTEs = sample(tes, mutatedCount)
                for (te in mutatedTEs) {
                    all_disabledTEs = sim.mutationsOfType(m3)
                    disabledTE = all_disabledTEs[all_disabledTEs.tag == te.tag]
                    if (size(disabledTE)) {
                        haplosome.removeMutations(te)
                        haplosome.addMutations(disabledTE)
                        next
                    }
                    haplosome.removeMutations(te)
                    disabledTE = haplosome.addNewDrawnMutation(m3, te.position)
                    disabledTE.tag = te.tag
                }
            }
        }
        return(T)
    }),

    slim_block(late(), {
        for (individual in sim.subpopulations.individuals) {
            for (haplosome in individual.haplosomes) {
                tes = haplosome.mutationsOfType(m2)
                teCount = tes.size()
                jumpCount = teCount %?% rpois(1, teCount * teJumpP) %else% 0
                if (jumpCount) {
                    jumpTEs = sample(tes, jumpCount)
                    for (te in jumpTEs) {
                        pos = rdunif(1, 0, L - 1)
                        jumpTE = haplosome.addNewDrawnMutation(m2, pos)
                        jumpTE.tag = sim.tag
                        sim.tag = sim.tag + 1
                    }
                }
            }
        }
    }),

    slim_block(5000, late(), {
        all_tes = sortBy(sim.mutationsOfType(m2), "position")
        all_disabledTEs = sortBy(sim.mutationsOfType(m3), "position")
        haplosomeCount = size(sim.subpopulations.haplosomes)
        catn("Active TEs:")
        for (te in all_tes) {
            cat("   TE at " + te.position + ": ")
            active = sim.mutationCounts(NULL, te)
            disabledTE = all_disabledTEs[all_disabledTEs.tag == te.tag]
            if (size(disabledTE) == 0) {
                disabled = 0
            } else {
                disabled = sim.mutationCounts(NULL, disabledTE)
                all_disabledTEs = all_disabledTEs[all_disabledTEs != disabledTE]
            }
            total = active + disabled
            cat("frequency " + format("%%0.3f", total/haplosomeCount) + ", ")
            catn(round(active/total * 100) + "%% active")
        }
        catn("\nCompletely disabled TEs: ")
        for (te in all_disabledTEs) {
            freq = sim.mutationFrequencies(NULL, te)
            cat("   TE at " + te.position + ": ")
            catn("frequency " + format("%%0.3f", freq))
        }
    })
)

attr(recipe_14_10_script, "original_slim") <- slimr::slim_get_recipe("14.10")
