## SLiM 6.0 recipe 20.3: A deterministic host-parasitoid model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_20_3_script <- slim_script(

    slim_block(all = initialize(), {
        defineConstant("K", 100)
        defineConstant("R", log(20))
        defineConstant("A", 0.015)
        defineConstant("S", 10^2)
        defineConstant("N0_host", asInteger((135.6217 + 0.01) * S))
        defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S))
    }),

    slim_block(host = initialize(), {
        initializeSpecies(avatar = "🐛", color = "cornflowerblue")
    }),

    slim_block(parasitoid = initialize(), {
        initializeSpecies(avatar = "🦟", color = "red")
    }),

    slim_block(1, early(), {
        host.addSubpop("p1", N0_host)
        parasitoid.addSubpop("p2", N0_parasitoid)
    }),

    slim_block(late(), {
        x1 = p1.individualCount/S
        x2 = p2.individualCount/S
        x1_prime = x1 * exp(R - x1/K - A * x2)
        x2_prime = x1 * (1 - exp(-A * x2))
        p1.setSubpopulationSize(asInteger(round(S * x1_prime)))
        p2.setSubpopulationSize(asInteger(round(S * x2_prime)))
    }),

    slim_block(250, late(), {
        
    })
)

attr(recipe_20_3_script, "original_slim") <- slimr::slim_get_recipe("20.3")
