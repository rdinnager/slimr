## SLiM 6.0 recipe 20.5: A continuous-space host-parasitoid model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_20_5_script <- slim_script(

    slim_block(all = initialize(), {
        defineConstant("K", 100)
        defineConstant("R", log(20))
        defineConstant("A", 0.015)
        defineConstant("SIDE", 10)
        defineConstant("S", SIDE * SIDE)
        defineConstant("N0_host", asInteger((135.6217 + 0.01) * S))
        defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S))
        defineConstant("S_P", 0.5)
        defineConstant("S_H", 0.2)
        defineConstant("D_H", 0.2)
        defineConstant("CROSS_SCRIPT", "subpop.addCrossed(individual, mate);")
        initializeSLiMModelType("nonWF")
        initializeInteractionType(1, "xy", maxDistance = S_P)
        i1.setInteractionFunction("l", asFloat(1))
        initializeInteractionType(2, "xy", maxDistance = S_H)
        i2.setInteractionFunction("l", asFloat(1))
    }),

    slim_block(host = initialize(), {
        initializeSpecies(avatar = "🐛", color = "cornflowerblue")
        initializeSLiMOptions(dimensionality = "xy")
    }),

    slim_block(parasitoid = initialize(), {
        initializeSpecies(avatar = "🦟", color = "red")
        initializeSLiMOptions(dimensionality = "xy")
    }),

    slim_block(2, Inf, first(), {
        host_pop = host.subpopulations
        hosts = host_pop.individuals
        parasitoid_pop = parasitoid.subpopulations
        parasitoids = parasitoid_pop.individuals
        i1.evaluate(c(host_pop, parasitoid_pop))
        i2.evaluate(host_pop)
        parasitoid_density_byhost = i1.localPopulationDensity(hosts, parasitoid_pop)
        parasitoids.tag = 0
        parasitoids.setValue("PREY_POS", NULL)
        P_parasitized_byhost = 1 - exp(-A * parasitoid_density_byhost)
        killed = (runif(hosts.size()) < P_parasitized_byhost)
        hosts.tag = asInteger(killed)
        preys = hosts[killed]
        for (prey in preys) {
            hunter = i1.drawByStrength(prey, 1, parasitoid_pop)
            preyPos = prey.spatialPosition
            preyPos = c(hunter.getValue("PREY_POS"), preyPos)
            hunter.tag = hunter.tag + 1
            hunter.setValue("PREY_POS", preyPos)
        }
        unhunted = hosts[!killed]
        host_density_by_unhunted = i2.localPopulationDensity(unhunted, host_pop)
        P_survives_by_unhunted = exp(-host_density_by_unhunted/K)
        survived = (runif(unhunted.size()) < P_survives_by_unhunted)
        dead = unhunted[!survived]
        dead.tag = 1
    }),

    slim_block(host = reproduction(), {
        if (individual.tag != 0) return
        mate = i2.drawByStrength(individual)
        if (mate.size()) {
            litterSize = rpois(1, exp(R))
            if (litterSize > 0) {
                offspring = sapply(seqLen(litterSize), CROSS_SCRIPT)
                positions = rep(individual.spatialPosition, litterSize)
                positions = positions + rnorm(litterSize * 2, 0, D_H)
                positions = p1.pointReflected(positions)
                offspring.setSpatialPosition(positions)
            }
        }
    }),

    slim_block(parasitoid = reproduction(), {
        litterSize = individual.tag
        if (litterSize > 0) {
            mate = i1.drawByStrength(individual)
            if (mate.size()) {
                offspring = sapply(seqLen(litterSize), CROSS_SCRIPT)
                offspring.setSpatialPosition(individual.getValue("PREY_POS"))
            }
        }
    }),

    slim_block(1, early(), {
        host.addSubpop("p1", N0_host)
        p1.setSpatialBounds(c(0, 0, SIDE, SIDE))
        p1.individuals.setSpatialPosition(p1.pointUniform(N0_host))
        parasitoid.addSubpop("p2", N0_parasitoid)
        p2.setSpatialBounds(c(0, 0, SIDE, SIDE))
        p2.individuals.setSpatialPosition(p2.pointUniform(N0_parasitoid))
    }),

    slim_block(host = survival(), {
        return((individual.age == 0))
    }),

    slim_block(parasitoid = survival(), {
        return((individual.age == 0))
    }),

    slim_block(250, late(), {
        
    })
)

attr(recipe_20_5_script, "original_slim") <- slimr::slim_get_recipe("20.5")
