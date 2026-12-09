## SLiM 6.0 recipe 20.8: Within-host reproduction in a host-pathogen model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_20_8_script <- slim_script(

    slim_block(all = initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K_MONKEY", 100)
        defineConstant("F_MONKEY", asFloat(3))
        defineConstant("G_MONKEY", 20)
        defineConstant("P_TRANSMISSION", 1e-04)
        defineConstant("SUPPRESSION_μ", 30000)
        defineConstant("SUPPRESSION_σ", 10000)
        defineConstant("SUPPRESSION_STRENGTH", 0.4)
        defineConstant("DEATH", 100000)
    }),

    slim_block(monkey = initialize(), {
        initializeSpecies(tickModulo = G_MONKEY, avatar = "🐵", color = "tan3")
        initializeSLiMOptions(keepPedigrees = T)
        initializeSex()
    }),

    slim_block(pathogen = initialize(), {
        initializeSpecies(avatar = "🦠", color = "chartreuse3")
    }),

    slim_block(all = 2, Inf, first(), {
        if (p1.individualCount == 0) stop(monkey.avatar + " extinct")
        if (pathogen.subpopulations.size() == 0) stop(pathogen.avatar + " extinct")
    }),

    slim_block(monkey = reproduction(p1, "F"), {
        litterSize = rpois(1, F_MONKEY)
        for (i in seqLen(litterSize)) {
            mate = subpop.sampleIndividuals(1, sex = "M")
            subpop.addCrossed(individual, mate)
        }
    }),

    slim_block(pathogen = reproduction(), {
        subpop.addCloned(individual)
    }),

    slim_block(all = 1, early(), {
        monkey.addSubpop("p1", K_MONKEY)
        initial_hosts = p1.sampleIndividuals(5, replace = F)
        pathogen.tag = 3
        for (initial_host in initial_hosts) {
            pathogen_subpop = pathogen.addSubpop(pathogen.tag, 1)
            pathogen_subpop.tag = initial_host.pedigreeID
            pathogen.tag = pathogen.tag + 1
        }
        logfile = community.createLogFile("host_pathogen_log.csv", logInterval = 1)
        logfile.addTick()
        logfile.addSubpopulationSize(p1)
        logfile.addPopulationSize(pathogen)
        logfile.addCustomColumn("host_count", "pathogen.subpopulations.size();")
        logfile.addMeanSDColumns("monkeyAge", "p1.individuals.age;")
    }),

    slim_block(monkey = early(), {
        p1.fitnessScaling = K_MONKEY/p1.individualCount
    }),

    slim_block(all = early(), {
        if (p1.individualCount > 1) {
            pathogenSubpops = pathogen.subpopulations
            allPathogens = pathogenSubpops.individuals
            isTransmitted = (rbinom(allPathogens.size(), 1, P_TRANSMISSION) == 1)
            moving = allPathogens[isTransmitted]
            for (ind in moving) {
                hostID = ind.subpopulation.tag
                currentHost = monkey.individualsWithPedigreeIDs(hostID)
                newHost = p1.sampleIndividuals(1, exclude = currentHost)
                newHostID = newHost.pedigreeID
                newSubpop = pathogenSubpops[pathogenSubpops.tag == newHostID]
                if (newSubpop.size() == 0) {
                    newSubpop = pathogen.addSubpop(pathogen.tag, 0)
                    pathogen.tag = pathogen.tag + 1
                    newSubpop.tag = newHostID
                    pathogenSubpops = c(pathogenSubpops, newSubpop)
                }
                newSubpop.takeMigrants(ind)
            }
        }
    }),

    slim_block(all = early(), {
        suppress_scale = SUPPRESSION_STRENGTH/dnorm(asFloat(0), asFloat(0), SUPPRESSION_σ)
        for (pathogenSubpop in pathogen.subpopulations) {
            popsize = asFloat(pathogenSubpop.individualCount)
            P_supp = (dnorm(popsize, SUPPRESSION_μ, SUPPRESSION_σ) * suppress_scale)
            P_death = popsize/DEATH
            if (runif(1) < P_supp) {
                pathogenSubpop.removeSubpopulation()
            } else if (runif(1) < P_death) {
                host = monkey.individualsWithPedigreeIDs(pathogenSubpop.tag)
                monkey.killIndividuals(host)
                pathogenSubpop.removeSubpopulation()
            }
        }
    }),

    slim_block(all = early(), {
        pathogenSubpops = pathogen.subpopulations
        for (host in p1.individuals) {
            hostID = host.pedigreeID
            pathogenSubpop = pathogenSubpops[pathogenSubpops.tag == hostID]
            if (pathogenSubpop.size() == 1) {
                pathogenCount = pathogenSubpop.individualCount
                hue = max(asFloat(0), asFloat(1) - pathogenCount/DEATH) * 0.15
                host.color = rgb2color(hsv2rgb(c(hue, 1, 1)))
            } else host.color = "cornflowerblue"
        }
    }),

    slim_block(monkey = survival(p1), {
        if (!surviving) {
            hostID = individual.pedigreeID
            pathogenSubpops = pathogen.subpopulations
            pathogenSubpop = pathogenSubpops[pathogenSubpops.tag == hostID]
            pathogenSubpop.removeSubpopulation()
        }
        return(NULL)
    }),

    slim_block(all = 2000, late(), {
        
    })
)

attr(recipe_20_8_script, "original_slim") <- slimr::slim_get_recipe("20.8")
