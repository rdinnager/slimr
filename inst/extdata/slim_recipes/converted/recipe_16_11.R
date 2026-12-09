## SLiM 6.0 recipe 16.11: Life-long monogamous mating
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_11_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("K", 500)
        defineConstant("R_AGE_M", 3)
        defineConstant("R_AGE_F", 4)
        defineConstant("FECUN", 0.2)
        initializeSLiMModelType("nonWF")
        initializeSex()
    }),

    slim_block(1, first(), {
        sim.addSubpop("p1", K)
        p1.individuals.age = rdunif(K, min = 0, max = 15)
        p1.individuals.tag = -1
    }),

    slim_block(first(), {
        mated_individuals = p1.individuals
        mated_individuals = mated_individuals[mated_individuals.tag >= 0]
        if (size(mated_individuals) > 0) {
            tags = mated_individuals.tag
            tag_counts = tabulate(tags)
            tags_to_fix = which(tag_counts == 1)
            unmated_indices = match(tags_to_fix, tags)
            mated_individuals[unmated_indices] %.% tag = -1
        }
        next_tag = max(p1.individuals.tag) + 1
        unmated_F = p1.subsetIndividuals(sex = "F", tag = -1, minAge = R_AGE_F)
        unmated_M = p1.subsetIndividuals(sex = "M", tag = -1, minAge = R_AGE_M)
        pair_count = min(size(unmated_F), size(unmated_M))
        unmated_F = sample(unmated_F, pair_count, replace = F)
        unmated_M = sample(unmated_M, pair_count, replace = F)
        for (f in slimr_zip(unmated_F, m = unmated_M, tag = seqLen(pair_count) + next_tag)) {
            f.tag = tag
            m.tag = tag
        }
    }),

    slim_block(reproduction(), {
        mated_F = p1.subsetIndividuals(sex = "F")
        mated_F = mated_F[mated_F.tag >= 0]
        mated_M = p1.subsetIndividuals(sex = "M")
        mated_M = mated_M[mated_M.tag >= 0]
        male_indices = match(mated_F.tag, mated_M.tag)
        mated_M = mated_M[male_indices]
        pair_count = size(mated_F)
        for (f in slimr_zip(mated_F, m = mated_M, c = rpois(pair_count, FECUN), new_tag = seqLen(pair_count))) {
            f.tag = new_tag
            m.tag = new_tag
            offspring = p1.addCrossed(f, m, count = c)
            offspring.tag = -1
        }
        self.active = 0
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(10000, late(), {
        
    })
)

attr(recipe_16_11_script, "original_slim") <- slimr::slim_get_recipe("16.11")
