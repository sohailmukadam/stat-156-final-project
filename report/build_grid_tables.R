library(dplyr);library(tidyr);library(ggplot2)
r<-readRDS('report/results_48.rds')
print(r%>%group_by(outcome,survey_weighting)%>%summarise(min=min(estimate),max=max(estimate),zero=sum(ci_lower<=0&ci_upper>=0),.groups='drop'))
print(r%>%filter(propensity_model=='Paper logistic',trimming=='None')%>%select(outcome,survey_weighting,estimator,estimate,ci_lower,ci_upper))
print(r%>%distinct(propensity_model,survey_weighting,trimming,ess,n_capped))
for(k in c('propensity_model','trimming','estimator')){
 k2<-setdiff(c('propensity_model','survey_weighting','trimming','outcome','estimator'),k)
 w<-r%>%select(all_of(k2),all_of(k),estimate)%>%pivot_wider(names_from=all_of(k),values_from=estimate)
 if(k=='propensity_model')print(range(w[['Interaction logistic']]-w[['Paper logistic']]))
 if(k=='trimming')print(range(w[['99th-percentile cap']]-w[['None']]))
 if(k=='estimator'){print(range(w[['Linear AIPW']]-w[['Paper IPTW']]));print(range(w[['Tree AIPW']]-w[['Paper IPTW']]))}
}
row<-function(...) paste0(paste(c(...),collapse=' & '),' \\\\')
ff<-function(x)sprintf('%.2f',x)
for(o in unique(r$outcome)){
 z<-r%>%filter(outcome==o)%>%arrange(survey_weighting,propensity_model,trimming,estimator)
 l<-apply(z,1,function(x)row(if(x[['propensity_model']]=='Paper logistic')'Main'else'Interaction',x[['survey_weighting']],if(x[['trimming']]=='None')'None'else'Cap',sub('Paper ','',x[['estimator']]),ff(as.numeric(x[['estimate']])),ff(as.numeric(x[['standard_error']])),paste0('[',ff(as.numeric(x[['ci_lower']])),', ',ff(as.numeric(x[['ci_upper']])),']')))
 writeLines(l,paste0('report/paper_assets/grid_',if(o=='Diastolic BP')'dbp'else'sbp','.tex'))
}
z<-r%>%filter(propensity_model=='Paper logistic',trimming=='None')
writeLines(apply(z,1,function(x)row(if(x[['outcome']]=='Diastolic BP')'DBP'else'SBP',x[['survey_weighting']],sub('Paper ','',x[['estimator']]),ff(as.numeric(x[['estimate']])),paste0('[',ff(as.numeric(x[['ci_lower']])),', ',ff(as.numeric(x[['ci_upper']])),']'))),'report/paper_assets/baseline_aipw.tex')
r$setting<-paste(ifelse(r$propensity_model=='Paper logistic','Main effects','Interactions'),ifelse(r$trimming=='None','No cap','99% cap'),sep='; ')
r$survey_weighting<-factor(r$survey_weighting,c('Off','On'),c('Without survey weights','With survey weights'))
p<-ggplot(r,aes(estimate,setting,color=estimator))+geom_vline(xintercept=0,linetype=2,color='grey60')+geom_errorbar(aes(xmin=ci_lower,xmax=ci_upper),orientation='y',position=position_dodge(.65),width=.16)+geom_point(position=position_dodge(.65),size=1.8)+facet_grid(outcome~survey_weighting)+theme_bw(base_size=10)+theme(legend.position='bottom')+labs(x='Estimated exposure effect (mm Hg), 95% interval',y=NULL,color=NULL)
ggsave('report/paper_assets/grid.pdf',p,width=8,height=5.4)

# Keep booktabs rules inside input files so TeX sees them in alignment mode.
for (fp in list.files("report/paper_assets", pattern="\\.tex$", full.names=TRUE)) {
  ll <- readLines(fp)
  if (!any(ll == "\\bottomrule")) writeLines(c(ll, "\\bottomrule"), fp)
}
