## SLiM 6.0 recipe 15.11: Dynamic population structure in nonWF models
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_11_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        subpop.addCrossed(individual, subpop.sampleIndividuals(1))
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10) %.% setValue("K", 500)
        sim.addSubpop("p2", 10) %.% setValue("K", 600)
    }),

    slim_block(early(), {
        for (subpop in sim.subpopulations) {
            K = subpop.getValue("K")
            subpop.fitnessScaling = K/subpop.individualCount
        }
    }),

    slim_block(5000, late(), {
        
    }),

    slim_block(999, late(), {
        sim.addSubpop("p3", 0) %.% setValue("K", 750)
    }),

    slim_block(1000, reproduction(), {
        founderCount = rdunif(1, 10, 20)
        p1_inds = p1.individuals
        p2_inds = p2.individuals
        all_inds = c(p1_inds, p2_inds)
        for (i in seqLen(founderCount)) {
            parent1 = sample(all_inds, 1)
            if (rdunif(1) < 0.2) parent2 = sample(p1_inds, 1) else parent2 = sample(p2_inds, 1)
            p3.addCrossed(parent1, parent2)
        }
        self.active = 0
    }),

    slim_block(1000, early(), {
        c(p1, p2) %.% fitnessScaling = asFloat(0)
    }),

    slim_block(1999, late(), {
        sim.addSubpop("p4", 0) %.% setValue("K", 100)
    }),

    slim_block(2000, reproduction(), {
        founderCount = rdunif(1, 10, 20)
        all_inds = p3.individuals
        for (i in seqLen(founderCount)) {
            parent1 = sample(all_inds, 1)
            parent2 = sample(all_inds, 1)
            p4.addCrossed(parent1, parent2)
        }
        self.active = 0
    })
)

attr(recipe_15_11_script, "original_slim") <- slimr::slim_get_recipe("15.11")
