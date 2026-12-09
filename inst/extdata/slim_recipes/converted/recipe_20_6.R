## SLiM 6.0 recipe 20.6: A coevolutionary host-parasitoid trait-matching model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_20_6_script <- slim_script(

    slim_block(all = initialize(), {
        defineConstant("K", 100)
        defineConstant("R", log(20))
        defineConstant("A", 0.015)
        defineConstant("S", 10^2)
        defineConstant("N0_host", asInteger((135.6217 + 0.01) * S))
        defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S))
        defineConstant("S_M", asFloat(1))
        defineConstant("S_S", asFloat(2))
        initializeSLiMModelType("nonWF")
    }),

    slim_block(host = initialize(), {
        initializeSpecies(avatar = "🐛", color = "cornflowerblue")
        initializeTrait("smell", "a")
        initializeMutationType("m1", NAN, "n", asFloat(0), 0.1) %.% convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 9999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(parasitoid = initialize(), {
        initializeSpecies(avatar = "🦟", color = "red")
        initializeTrait("target", "a")
        initializeMutationType("m2", NAN, "n", asFloat(0), 0.1) %.% convertToSubstitution = T
        initializeGenomicElementType("g2", m2, asFloat(1))
        initializeGenomicElement(g2, 0, 9999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(2, Inf, first(), {
        hosts = host.subpopulations.individuals
        parasitoids = parasitoid.subpopulations.individuals
        x1 = hosts.size()/S
        x2 = parasitoids.size()/S
        host_smells = hosts.smell
        parasitoid_targets = parasitoids.target
        mean_parasitoid_target = mean(parasitoid_targets)
        scale = dnorm(asFloat(0), asFloat(0), S_M)
        host_match = dnorm(host_smells, mean_parasitoid_target, S_M)/scale
        parasitoids.tag = 0
        P_parasitized_byhost = 1 - exp(-A * x2 * host_match)
        killed = rbinom(hosts.size(), 1, P_parasitized_byhost)
        hosts.tag = killed
        hunters = sapply(hosts[killed == 1], "sample(parasitoids, 1, " + "weights=dnorm(applyValue.smell - parasitoid_targets, 0.0, S_M));")
        for (hunter in hunters) hunter.tag = hunter.tag + 1
        survivors = hosts[killed == 0]
        P_survives = exp(-x1/K)
        survived = rbinom(survivors.size(), 1, P_survives)
        dead = survivors[survived == 0]
        dead.tag = 1
    }),

    slim_block(host = reproduction(), {
        if (individual.tag != 0) return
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
        log = community.createLogFile("host-parasite log.txt", logInterval = 1)
        log.addTick()
        log.addPopulationSize(host)
        log.addMeanSDColumns("host", "p1.individuals.smell;")
        log.addPopulationSize(parasitoid)
        log.addMeanSDColumns("parasitoid", "p2.individuals.target;")
    }),

    slim_block(early(), {
        scale = dnorm(asFloat(0), asFloat(0), S_S)
        host.demandPhenotype(NULL, NULL)
        hosts = host.subpopulations.individuals
        phenotypes = hosts.smell
        hosts.fitnessScaling = dnorm(phenotypes, asFloat(0), S_S)/scale
        parasitoid.demandPhenotype(NULL, NULL)
        parasitoids = parasitoid.subpopulations.individuals
        phenotypes = parasitoids.target
        parasitoids.fitnessScaling = dnorm(phenotypes, asFloat(0), S_S)/scale
        hosts[hosts.age > 0] %.% fitnessScaling = asFloat(0)
        parasitoids[parasitoids.age > 0] %.% fitnessScaling = asFloat(0)
    }),

    slim_block(10000, late(), {
        
    })
)

attr(recipe_20_6_script, "original_slim") <- slimr::slim_get_recipe("20.6")
