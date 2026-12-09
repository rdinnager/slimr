## SLiM 6.0 recipe 16.12: Generating monozygotic twins
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_12_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("MU", 1e-07)
        defineConstant("P_MZTWIN", 0.02)
        defineConstant("K", 500)
        initializeSLiMModelType("nonWF")
        initializeSex()
        initializeMutationType("m1", 0.5, "f", asFloat(0)) %.% convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 10000000 - 1)
        initializeMutationRate(MU)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(NULL, "F"), {
        mate = subpop.sampleIndividuals(1, sex = "M")
        if (runif(1) < (1 - P_MZTWIN)) {
            child1 = subpop.addCrossed(individual, mate)
            child2 = subpop.addCrossed(individual, mate)
        } else {
            ind_haplos = sample(individual.haplosomes, 2, replace = F)
            mate_haplos = sample(mate.haplosomes, 2, replace = F)
            breaks1 = sim.chromosome.drawBreakpoints(individual)
            breaks2 = sim.chromosome.drawBreakpoints(mate)
            sex = sample(c("M", "F"), 1)
            twin1 = subpop.addRecombinant(ind_haplos[0], ind_haplos[1], breaks1, mate_haplos[0], mate_haplos[1], breaks2, sex, individual, mate, randomizeStrands = F)
            sim.chromosome.setMutationRate(asFloat(0))
            twin2 = subpop.addRecombinant(ind_haplos[0], ind_haplos[1], breaks1, mate_haplos[0], mate_haplos[1], breaks2, sex, individual, mate, randomizeStrands = F)
            sim.chromosome.setMutationRate(MU)
            tick = community.tick
            twin1_muts_hap0 = twin1.haplosomes[0] %.% mutations
            twin1_newmuts_hap0 = twin1_muts_hap0[twin1_muts_hap0.originTick == tick]
            twin2.haplosomes[0] %.% addMutations(twin1_newmuts_hap0)
            twin1_muts_hap1 = twin1.haplosomes[1] %.% mutations
            twin1_newmuts_hap1 = twin1_muts_hap1[twin1_muts_hap1.originTick == tick]
            twin2.haplosomes[1] %.% addMutations(twin1_newmuts_hap1)
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", K)
    }),

    slim_block(1, 2000, early(), {
        p1.fitnessScaling = K/p1.individualCount
    })
)

attr(recipe_16_12_script, "original_slim") <- slimr::slim_get_recipe("16.12")
