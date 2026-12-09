## SLiM 6.0 recipe 17.17: A spatial epidemiological S-I-R model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_17_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeSLiMOptions(dimensionality = "xy", periodicity = "xy")
        defineConstant("K", 10000)
        defineConstant("S", 0.01)
        defineConstant("HEALTH_S", 0)
        defineConstant("HEALTH_I", 1)
        defineConstant("HEALTH_R", 2)
        defineConstant("FERTILITY", 0.05)
        defineConstant("INFECTIVITY", 4)
        defineConstant("RATE_DEATH", 0.3)
        defineConstant("RATE_CLEAR", 0.05)
        defineConstant("MAX_AGE", asFloat(100))
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
        initializeInteractionType(1, "xy", reciprocal = T, maxDistance = S * 3)
        i1.setInteractionFunction("n", asFloat(1), S)
        initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.05)
    }),

    slim_block(2, Inf, first(), {
        i2.evaluate(p1)
    }),

    slim_block(reproduction(), {
        litterSize = rpois(1, FERTILITY)
        if (litterSize) {
            mate = i2.nearestNeighbors(individual, 1)
            if (mate.size()) for (i in seqLen(litterSize)) {
                    offspring = subpop.addCrossed(individual, mate)
                    pos = individual.spatialPosition + rnorm(2, 0, 0.005)
                    offspring.setSpatialPosition(p1.pointPeriodic(pos))
                    offspring.tag = HEALTH_S
                }
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", K)
        p1.individuals.setSpatialPosition(p1.pointUniform(K))
        p1.individuals.tag = HEALTH_S
    }),

    slim_block(100, early(), {
        target = p1.sampleIndividuals(1, tag = HEALTH_S)
        target.tag = HEALTH_I
    }),

    slim_block(early(), {
        i1.evaluate(p1)
        inds = p1.individuals
        competition = i1.totalOfNeighborStrengths(inds)
        competition = (competition + 1)/(2 * PI * S^2)
        inds.fitnessScaling = K/competition
        age_mortality = sqrt((MAX_AGE - inds.age)/MAX_AGE)
        inds.fitnessScaling = inds.fitnessScaling * age_mortality
        infected = inds[inds.tag == HEALTH_I]
        for (ind in infected) {
            contacts = i1.drawByStrength(ind, rpois(1, INFECTIVITY))
            for (contact in contacts) {
                if (contact.tag == HEALTH_S) {
                    strength = i1.strength(ind, contact)
                    if (runif(1) < strength) contact.tag = HEALTH_I
                }
            }
            if (runif(1) < RATE_DEATH) ind.fitnessScaling = asFloat(0)
            if (runif(1) < RATE_CLEAR) ind.tag = HEALTH_R
        }
    }),

    slim_block(late(), {
        inds = p1.individuals
        for (ind in inds) {
            newPos = ind.spatialPosition + runif(2, -0.005, 0.005)
            ind.setSpatialPosition(p1.pointPeriodic(newPos))
        }
        inds_tags = inds.tag
        inds[inds_tags == HEALTH_S] %.% color = "green"
        inds[inds_tags == HEALTH_I] %.% color = "red"
        inds[inds_tags == HEALTH_R] %.% color = "blue"
    }),

    slim_block(1, 1000, late(), {
        tags = p1.individuals.tag
        cat(sum(tags == HEALTH_S) + ", " + sum(tags == HEALTH_I) + ", " + sum(tags == HEALTH_R) + ", ")
        if ((sum(tags == HEALTH_I) == 0) & (sim.cycle >= 100)) {
            catn("\nLOST in cycle " + sim.cycle)
            sim.simulationFinished()
        }
    })
)

attr(recipe_17_17_script, "original_slim") <- slimr::slim_get_recipe("17.17")
