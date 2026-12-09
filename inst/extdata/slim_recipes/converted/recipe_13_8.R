## SLiM 6.0 recipe 13.8: A model with two quantitative traits and pleiotropy
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_8_script <- slim_script(

    slim_function("void", name = "updatePlot", return_type = "void", body = {
        if (exists("slimgui")) {
            plot = slimgui.createPlot("Adaptive Walk", xrange = c(-10, 30), yrange = c(-30, 10), xlab = "phenotype 1", ylab = "phenotype 2")
            plot.points(START1, START2, symbol = 21, color = "red", size = asFloat(3))
            plot.points(OPT1, OPT2, symbol = 21, color = "green", size = asFloat(3))
            plot.text(START1, START2, "start", size = 15, adj = c(0.5, 2.5))
            plot.text(OPT1, OPT2, "optimum", size = 15, adj = c(0.5, 2.5))
            plot.lines(HIST[, 0], HIST[, 1], "black")
            plot.points(HIST[, 0], HIST[, 1], 16, "black", size = 0.5)
        }
    }),

    slim_block(initialize(), {
        defineConstant("START1", -asFloat(5))
        defineConstant("START2", asFloat(5))
        defineConstant("OPT1", asFloat(20))
        defineConstant("OPT2", -asFloat(20))
        initializeTrait("trait1", "additive", baselineOffset = START1)
        initializeTrait("trait2", "additive", baselineOffset = START2)
        initializeMutationType("m1", NAN, "f", asFloat(0))
        initializeMutationType("m2", NAN, "f", asFloat(0))
        m2.color = "red"
        m2.logMutationData(enable = T, effectSize = T)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElementType("g2", c(m1, m2), c(asFloat(1), 0.1))
        initializeGenomicElement(g1, 0, 39999)
        initializeGenomicElement(g2, 40000, 49999)
        initializeGenomicElement(g1, 50000, 79999)
        initializeGenomicElement(g2, 80000, 89999)
        initializeGenomicElement(g1, 90000, 99999)
        initializeRecombinationRate(1e-08)
        initializeMutationRate(1e-07)
        defineConstant("QTL_mu", c(asFloat(0), asFloat(0)))
        defineConstant("QTL_cov", 0.25)
        defineConstant("QTL_sigma", matrix(c(1, QTL_cov, QTL_cov, 1), nrow = 2))
        catn("\nQTL DES means: ")
        print(QTL_mu)
        catn("\nQTL DES variance-covariance matrix: ")
        print(QTL_sigma)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        defineGlobal("HIST", matrix(c(sim.traits) %.% baselineOffsetH, nrow = 1))
        updatePlot()
    }),

    slim_block(mutation(m2), {
        effects = rmvnorm(1, QTL_mu, QTL_sigma)
        mut.setEffectSizeForTrait(NULL, effects)
        return(T)
    }),

    slim_block(late(), {
        sim.demandPhenotype(NULL, NULL)
        inds = sim.subpopulations.individuals
        effects1 = asFloat(1) + dnorm(inds.trait1, OPT1, asFloat(15)) * asFloat(10)
        effects2 = asFloat(1) + dnorm(inds.trait2, OPT2, asFloat(15)) * asFloat(10)
        inds.fitnessScaling = effects1 * effects2
    }),

    slim_block(1, 1000000, late(), {
        if (sim.cycle%%1000 != 0) return
        inds = sim.subpopulations.individuals
        p1_mean = mean(inds.trait1)
        p2_mean = mean(inds.trait2)
        catn()
        catn("Cycle: " + sim.cycle)
        catn("Mean phenotype 1: " + p1_mean + " (" + OPT1 + ")")
        catn("Mean phenotype 2: " + p2_mean + " (" + OPT2 + ")")
        defineGlobal("HIST", rbind(HIST, c(p1_mean, p2_mean)))
        updatePlot()
        if ((abs(p1_mean - OPT1) > asFloat(1)) | (abs(p2_mean - OPT2) > asFloat(1))) return
        m2_subs = sim.substitutionsOfType(m2)
        catn("\nfixed QTL mutations (f: e1, e2):")
        for (sub in m2_subs) catn("1.0: " + sub.trait1EffectSize + ", " + sub.trait2EffectSize)
        m2muts = sim.mutationsOfType(m2)
        m2freqs = sim.mutationFrequencies(NULL, m2muts)
        o = order(m2freqs, ascending = F)
        m2muts = m2muts[o]
        m2freqs = m2freqs[o]
        m2e1 = m2muts.trait1EffectSize
        m2e2 = m2muts.trait2EffectSize
        catn("\nsegregating QTL mutations (f: e1, e2):")
        for (freq in slimr_zip(m2freqs, e1 = m2e1, e2 = m2e2)) catn(freq + ": " + e1 + ", " + e2)
        ft1 = m2_subs.trait1EffectSize
        ft2 = m2_subs.trait2EffectSize
        cov_fixed = cov(ft1, ft2)
        catn("\nCovariance of effects among fixed QTLs: " + cov_fixed)
        catn("\nCovariance of effects specified by the QTL DES: " + QTL_cov)
        if (exists("slimgui")) {
            effectData = m2.loggedData(kind = "values", effectSize = T)
            dt1 = effectData.getValue("trait1EffectSize")
            dt2 = effectData.getValue("trait2EffectSize")
            plot = slimgui.createPlot("Effect Sizes", xrange = c(-asFloat(4), asFloat(4)), yrange = c(-asFloat(4), asFloat(4)), xlab = "trait 1 effect size", ylab = "trait 2 effect size")
            plot.segments(x1 = rep(asFloat(0), size(dt1)), y1 = rep(asFloat(0), size(dt2)), x2 = dt1, y2 = dt2, color = "black", lwd = asFloat(0), alpha = 0.2)
            plot.segments(x1 = rep(asFloat(0), size(m2_subs)), y1 = rep(asFloat(0), size(m2_subs)), x2 = ft1, y2 = ft2, color = "red", lwd = asFloat(1))
            plot.addLegend("topLeft")
            plot.legendLineEntry("drawn", "black", lwd = asFloat(2))
            plot.legendLineEntry("fixed", "red", lwd = asFloat(2))
        }
        sim.simulationFinished()
    })
)

attr(recipe_13_8_script, "original_slim") <- slimr::slim_get_recipe("13.8")
