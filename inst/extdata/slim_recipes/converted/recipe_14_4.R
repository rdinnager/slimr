## SLiM 6.0 recipe 14.4: Modeling chromosomal inversions with a recombination() callback
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_4_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 1000000)
        defineConstant("INV_LENGTH", 500000)
        defineConstant("INV_START", asInteger(L/2 - INV_LENGTH/2))
        defineConstant("INV_END", INV_START + INV_LENGTH - 1)
        defineConstant("N", 500)
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        initializeMutationType("m3", 0.5, "f", asFloat(0))
        c(m2, m3) %.% convertToSubstitution = T
        c(m2, m3) %.% color = "red"
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", N)
        inverted = sample(p1.haplosomes, 100)
        inverted.addNewDrawnMutation(m2, INV_START)
        inverted.addNewDrawnMutation(m3, INV_END)
    }),

    slim_block(mutationEffect(m2), {
        f = sim.mutationFrequencies(NULL, mut)
        return(asFloat(1) - (f - 0.5) * 0.2)
    }),

    slim_block(5000, late(), {
        sim.outputFixedMutations()
        pos = sim.substitutions.position
        catn(sum((pos >= INV_START) & (pos < INV_END)) + " inside.")
        catn(sum((pos < INV_START) | (pos >= INV_END)) + " outside.")
    }),

    slim_block(recombination(), {
        gm1 = haplosome1.containsMarkerMutation(m2, INV_START)
        gm2 = haplosome2.containsMarkerMutation(m2, INV_START)
        if (!(gm1 | gm2)) {
            return(F)
        }
        inInv = (breakpoints > INV_START) & (breakpoints <= INV_END)
        if (sum(inInv)%%2 == 0) {
            return(F)
        }
        if (gm1 & gm2) {
            left = (breakpoints == INV_START)
            right = (breakpoints == INV_END + 1)
            breakpoints = sort(c(breakpoints[!(left | right)], c(INV_START, INV_END + 1)[c(sum(left) == 0, sum(right) == 0)]))
            return(T)
        } else {
            breakpoints = sim.chromosomes.drawBreakpoints(individual)
        }
        return(T)
    })
)

attr(recipe_14_4_script, "original_slim") <- slimr::slim_get_recipe("14.4")
