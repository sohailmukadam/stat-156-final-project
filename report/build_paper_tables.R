library(dplyr);library(tidyr);library(survey);library(ggplot2)
d<-readRDS('data/nhanes_clean.rds')
dir.create('report/paper_assets',showWarnings=FALSE)
des<-svydesign(id=~SDMVPSU,strata=~SDMVSTRA,weights=~WTMECPRP,nest=TRUE,data=d)
f<-factor(smk_cat)~factor(RIAGENDR)+factor(RIDAGEYR)+factor(RIDRETH1)+factor(poverty_cat)
pu<-glm(f,data=d,family=quasibinomial());ps<-svyglm(f,design=des,family=quasibinomial())
d$pu<-predict(pu,type='response');d$ps<-as.numeric(predict(ps,newdata=d,type='response'))
d$wu<-ifelse(d$smk_cat==1,1/d$pu,1/(1-d$pu));d$ws<-ifelse(d$smk_cat==1,1/d$ps,1/(1-d$ps))
fmt<-function(x) sprintf('%.2f',x)
row<-function(...) paste0(paste(c(...),collapse=' & '),' \\\\')
lines<-c()
for(v in c('avg_systolic_bp','avg_diastolic_bp','RIDAGEYR')){
 z<-svymean(reformulate(v),des);lab<-c(avg_systolic_bp='Systolic BP (mm Hg)',avg_diastolic_bp='Diastolic BP (mm Hg)',RIDAGEYR='Age (years)')[[v]]
 lines<-c(lines,row(lab,sprintf('%.2f (%.2f)',mean(d[[v]]),sd(d[[v]])/sqrt(nrow(d))),sprintf('%.2f (%.2f)',coef(z),SE(z))))
}
vars<-list('Household smoker'=d$smk_cat==1,'Female'=d$RIAGENDR==2,'Mexican American'=d$RIDRETH1==1,'Other Hispanic'=d$RIDRETH1==2,'Non-Hispanic White'=d$RIDRETH1==3,'Non-Hispanic Black'=d$RIDRETH1==4,'Other race / multiracial'=d$RIDRETH1==5,'PIR below 1.3'=d$poverty_cat==1,'PIR 1.3--3.5'=d$poverty_cat==2,'PIR above 3.5'=d$poverty_cat==3,'PIR unknown'=d$poverty_cat==4)
for(lab in names(vars)){x<-vars[[lab]];lines<-c(lines,row(lab,sprintf('%.1f\\%%',100*mean(x)),sprintf('%.1f\\%%',100*weighted.mean(x,d$WTMECPRP))))}
writeLines(lines,'report/paper_assets/descriptives.tex')
X<-model.matrix(~factor(RIAGENDR)+factor(RIDAGEYR)+factor(RIDRETH1)+factor(poverty_cat),d)[,-1]
a<-d$smk_cat==1
smd<-function(w) apply(X,2,function(x)(weighted.mean(x[a],w[a])-weighted.mean(x[!a],w[!a]))/sqrt((var(x[a])+var(x[!a]))/2))
bal<-data.frame(covariate=colnames(X),raw=smd(rep(1,nrow(d))),survey=smd(d$WTMECPRP),iptw=smd(d$wu),combined=smd(d$WTMECPRP*d$ws))
write.csv(bal,'report/paper_assets/balance.csv',row.names=FALSE)
print(bal);print(sapply(bal[-1],function(x)max(abs(x))))
print(summary(d$pu));print(summary(d$ps));print(range(d$ws));print(c(ess_svy=sum(d$WTMECPRP)^2/sum(d$WTMECPRP^2),ess_comb=sum(d$WTMECPRP*d$ws)^2/sum((d$WTMECPRP*d$ws)^2)))
rep<-list()
for(y in c('avg_diastolic_bp','avg_systolic_bp')){
 fy<-reformulate('factor(smk_cat)',y)
 designs<-list(None=NULL,Survey=des)
 for(sw in c(FALSE,TRUE)) for(adj in c(FALSE,TRUE)){
 ff<-if(adj) reformulate(c('factor(smk_cat)','factor(RIAGENDR)','factor(RIDAGEYR)','factor(RIDRETH1)','factor(poverty_cat)'),y) else fy
 m<-if(sw)svyglm(ff,design=des)else glm(ff,data=d)
 ci<-confint(m)[2,];rep[[length(rep)+1]]<-data.frame(outcome=y,method=if(adj)'Adjusted regression'else 'Unadjusted regression',survey=sw,estimate=coef(m)[2],lo=ci[1],hi=ci[2])
 }
 for(sw in c(FALSE,TRUE)){
 if(sw){d$fw<-d$WTMECPRP*d$ws;ds<-svydesign(id=~SDMVPSU,strata=~SDMVSTRA,weights=~fw,nest=TRUE,data=d);m<-svyglm(fy,design=ds)}else m<-glm(fy,data=d,weights=wu)
 ci<-confint(m)[2,];rep[[length(rep)+1]]<-data.frame(outcome=y,method='IPTW',survey=sw,estimate=coef(m)[2],lo=ci[1],hi=ci[2])
 }
}
rep<-bind_rows(rep);write.csv(rep,'report/paper_assets/replication.csv',row.names=FALSE)
writeLines(apply(rep,1,function(z)row(if(z[['outcome']]=='avg_diastolic_bp')'DBP'else'SBP',z[['method']],if(z[['survey']]=='TRUE')'Yes'else'No',fmt(as.numeric(z[['estimate']])),paste0('[',fmt(as.numeric(z[['lo']])),', ',fmt(as.numeric(z[['hi']])),']'))),'report/paper_assets/replication.tex')
# Display balance for every factor level using the same fixed standardization denominator.
bl<-bal%>%pivot_longer(-covariate,names_to='Weighting',values_to='SMD')
bl$covariate<-sub('factor\\(([^)]+)\\)','\\1: ',bl$covariate)
bl$covariate<-factor(bl$covariate,rev(unique(bl$covariate)))
p<-ggplot(bl,aes(abs(SMD),covariate,color=Weighting,shape=Weighting))+geom_vline(xintercept=.1,linetype=2,color='grey60')+geom_point(size=2)+theme_bw(base_size=10)+theme(legend.position='bottom')+labs(x='Absolute standardized mean difference',y=NULL,color=NULL,shape=NULL)
ggsave('report/paper_assets/balance.pdf',p,width=7,height=4)

# Keep booktabs rules inside input files so TeX sees them in alignment mode.
for (fp in list.files("report/paper_assets", pattern="\\.tex$", full.names=TRUE)) {
  ll <- readLines(fp)
  if (!any(ll == "\\bottomrule")) writeLines(c(ll, "\\bottomrule"), fp)
}
