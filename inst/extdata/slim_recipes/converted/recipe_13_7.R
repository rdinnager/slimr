## SLiM 6.0 recipe 13.7: Phenotypic plasticity
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_7_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("BASELINE", 15.2)
        defineConstant("OPT", 17.16)
        defineConstant("END", 10000)
        initializeTrait("bodyLength", "additive", baselineOffset = BASELINE, individualOffsetMean = asFloat(0), individualOffsetSD = 0.35)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", NAN, "n", asFloat(0), 0.1)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.002))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
        palette = Palette(c(asFloat(15), OPT, asFloat(18)), c("red", "green", "blue"))
        sim.bodyLength.individualPhenotypePalette = palette
        defineGlobal("HIST_GENS", NULL)
        defineGlobal("HIST_MEAN", NULL)
        defineGlobal("HIST_25", NULL)
        defineGlobal("HIST_75", NULL)
        defineGlobal("HIST_NONPLASTIC", NULL)
        defineGlobal("HIST_NP_25", NULL)
        defineGlobal("HIST_NP_75", NULL)
        defineGlobal("HIST_OFF", NULL)
        defineGlobal("HIST_H2", NULL)
    }),

    slim_block(late(), {
        sim.demandPhenotype(NULL, "bodyLength")
        inds = p1.individuals
        phenotype = inds.bodyLength
        additive = phenotype - inds.bodyLengthOffset
        plasticity = pmax(-1.23, pmin(1.23, (OPT - additive)/asFloat(2)))
        nonplastic = phenotype
        phenotype = nonplastic + plasticity
        fitness = dnorm(phenotype, OPT, 0.5)/dnorm(OPT, OPT, asFloat(2))
        inds.fitnessScaling = fitness
        if (community.tick%%10 == 1) {
            defineGlobal("HIST_GENS", c(HIST_GENS, community.tick))
            defineGlobal("HIST_MEAN", c(HIST_MEAN, mean(phenotype)))
            defineGlobal("HIST_25", c(HIST_25, quantile(phenotype, 0.25)))
            defineGlobal("HIST_75", c(HIST_75, quantile(phenotype, 0.75)))
            defineGlobal("HIST_NONPLASTIC", c(HIST_NONPLASTIC, mean(nonplastic)))
            defineGlobal("HIST_NP_25", c(HIST_NP_25, quantile(nonplastic, 0.25)))
            defineGlobal("HIST_NP_75", c(HIST_NP_75, quantile(nonplastic, 0.75)))
            defineGlobal("HIST_OFF", c(HIST_OFF, sim.bodyLength.compositeOffsetH))
            defineGlobal("HIST_H2", c(HIST_H2, var(additive)/var(phenotype)))
            plot = slimgui.createPlot("Phenotype ~ Generation", xrange = c(1, END), yrange = c(14, 18), xlab = "Generation", ylab = "Body length", width = 600, height = 200)
            plot.abline(h = BASELINE, color = "chartreuse3", lwd = 1)
            plot.abline(h = OPT, color = "cornflowerblue", lwd = 1)
            plot.lines(HIST_GENS, HIST_MEAN, color = "red", lwd = asFloat(2))
            plot.lines(HIST_GENS, HIST_25, color = "pink", lwd = asFloat(1))
            plot.lines(HIST_GENS, HIST_75, color = "pink", lwd = asFloat(1))
            plot.lines(HIST_GENS, HIST_NONPLASTIC, color = "green", lwd = asFloat(2))
            plot.lines(HIST_GENS, HIST_NP_25, color = "lightgreen", lwd = asFloat(1))
            plot.lines(HIST_GENS, HIST_NP_75, color = "lightgreen", lwd = asFloat(1))
            plot.lines(HIST_GENS, HIST_OFF, color = "black", lwd = asFloat(1))
            plot = slimgui.createPlot("Heritability ~ Generation", xrange = c(1, END), yrange = c(asFloat(0), asFloat(1)), xlab = "Generation", ylab = "Heritability (h2)", width = 600, height = 200)
            plot.abline(v = sim.substitutionsOfType(m2) %.% originTick, color = "gray")
            plot.lines(HIST_GENS, HIST_H2, color = "red", lwd = asFloat(2))
        }
    }),

    slim_block(END, late(), {
        
    })
)

attr(recipe_13_7_script, "original_slim") <- slimr::slim_get_recipe("13.7")
