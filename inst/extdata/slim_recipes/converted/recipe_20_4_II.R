## SLiM 6.0 recipe 20.4: An individual-based host-parasitoid model II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_20_4_II_script <- slim_script(

    slim_block(all = initialize(), {
        defineConstant("K", 100)
        defineConstant("R", log(20))
        defineConstant("A", 0.015)
        defineConstant("S", 10^2)
        defineConstant("N0_host", asInteger((135.6217 + 0.01) * S))
        defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S))
        initializeSLiMModelType("nonWF")
    }),

    slim_block(host = initialize(), {
        initializeSpecies(avatar = "🐛", color = "cornflowerblue")
    }),

    slim_block(parasitoid = initialize(), {
        initializeSpecies(avatar = "🦟", color = "red")
    }),

    slim_block(host = reproduction(), {
        litterSize = rpois(1, exp(R))
        if (litterSize > 0) {
            mate = subpop.sampleIndividuals(1, exclude = individual)
            for (i in seqLen(litterSize)) subpop.addCrossed(individual, mate)
        }
    }),

    slim_block(parasitoid = reproduction(), {
        litterSize = individual.tag
        if (litterSize > 0) {
            mate = subpop.sampleIndividuals(1, exclude = individual)
            for (i in seqLen(litterSize)) subpop.addCrossed(individual, mate)
        }
    }),

    slim_block(1, early(), {
        host.addSubpop("p1", N0_host)
        parasitoid.addSubpop("p2", N0_parasitoid)
    }),

    slim_block(early(), {
        hosts = host.subpopulations.individuals
        parasitoids = parasitoid.subpopulations.individuals
        host_age = hosts.age
        hosts[host_age > 0] %.% fitnessScaling = asFloat(0)
        parasitoid_age = parasitoids.age
        parasitoids[parasitoid_age > 0] %.% fitnessScaling = asFloat(0)
        hosts = hosts[host_age == 0]
        parasitoids = parasitoids[parasitoid_age == 0]
        x1 = hosts.size()/S
        x2 = parasitoids.size()/S
        parasitoids.tag = 0
        P_parasitized = 1 - exp(-A * x2)
        luck = rbinom(hosts.size(), 1, P_parasitized)
        dead = hosts[luck == 1]
        dead.fitnessScaling = asFloat(0)
        hunters = sample(parasitoids, dead.size(), replace = T)
        for (hunter in hunters) hunter.tag = hunter.tag + 1
        hosts = hosts[luck == 0]
        P_survives = exp(-x1/K)
        luck = rbinom(hosts.size(), 1, P_survives)
        dead = hosts[luck == 0]
        dead.fitnessScaling = asFloat(0)
    }),

    slim_block(250, late(), {
        
    })
)

attr(recipe_20_4_II_script, "original_slim") <- slimr::slim_get_recipe("20.4_II")
