********************************************************************************
* Project : The Changing Nature of Work: What can we learn from Time Use Diaries?
* Author  : F. Foliano, R. Riley, L. Brown
* Purpose : Annual Population Survey person files 2012-2024 (UKDS,
*           Jan-Dec datasets) appended and harmonised: WFH, weights, sex,
*           qualification, age, health. -> data/aps/prediction.dta
*           (input to fig1_aps_wfh.do and tableC3_aps.do)
* Run from the do/ folder (master.do). Paths are relative.
********************************************************************************

clear
glo data "../data/aps"
glo dt1  "../data/aps"
glo fig  "../figures"

set scheme s1color

use "$data/UKDA-7274-stata/stata/stata13/apsp_jd12_eul_pwta18.dta", clear
keep PWTA18 NPWT18 AGE SEX SATIS HIQUAL11 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOVTOF SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMITA PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT18 weight
rename PWTA18 weight2

gen healthpr=LIMITA>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2011
gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1 if (month==1 | month==2)
replace t2=2 if (month==3 | month==4)
replace t2=3 if (month==5 | month==6)
replace t2=4 if (month==7 | month==8)
replace t2=5 if (month==9 | month==10)
replace t2=6 if (month==11 | month==12)

replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL11<0)
gen hiqual1=(HIQUAL11>=1 & HIQUAL11<=26)
gen hiqual2=( HIQUAL11>=27 & HIQUAL11<=58)
gen hiqual3=( HIQUAL11>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

tostring GOVTOF, replace force
replace GOVTOF	=	"E12000001"	if GOVTOF	==	"1"
replace GOVTOF	=	"E12000002"	if GOVTOF	==	"2" | GOVTOF	== "3"
replace GOVTOF	=	"E12000003"	if GOVTOF	==	"4"
replace GOVTOF	=	"E12000004"	if GOVTOF	==	"5"
replace GOVTOF	=	"E12000005"	if GOVTOF	==	"6"
replace GOVTOF	=	"E12000006"	if GOVTOF	==	"7"
replace GOVTOF	=	"E12000007"	if GOVTOF	==	"8"
replace GOVTOF	=	"E12000008"	if GOVTOF	==	"9"
replace GOVTOF	=	"E12000009"	if GOVTOF	==	"10"
replace GOVTOF	=	"N92000002"	if GOVTOF	==	"13"
replace GOVTOF	=	"S92000003"	if GOVTOF	==	"12"
replace GOVTOF	=	"W92000004"	if GOVTOF	==	"11"
rename GOVTOF areacode

gen t=1

tempfile aps12
save "`aps12'"

use "$data/UKDA-7536-stata/stata/stata13/apsp_jd13_eul_pwta18.dta", clear
keep PWTA18 NPWT18 AGE SEX SATIS HIQUAL11 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOVTOF SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT18 weight
rename PWTA18 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2012

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+6 if (month==1 | month==2)
replace t2=2+6 if (month==3 | month==4)
replace t2=3+6 if (month==5 | month==6)
replace t2=4+6 if (month==7 | month==8)
replace t2=5+6 if (month==9 | month==10)
replace t2=6+6 if (month==11 | month==12)

replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL11<0)
gen hiqual1=(HIQUAL11>=1 & HIQUAL11<=26)
gen hiqual2=( HIQUAL11>=27 & HIQUAL11<=58)
gen hiqual3=( HIQUAL11>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

tostring GOVTOF, replace force
replace GOVTOF	=	"E12000001"	if GOVTOF	==	"1"
replace GOVTOF	=	"E12000002"	if GOVTOF	==	"2" | GOVTOF	== "3"
replace GOVTOF	=	"E12000003"	if GOVTOF	==	"4"
replace GOVTOF	=	"E12000004"	if GOVTOF	==	"5"
replace GOVTOF	=	"E12000005"	if GOVTOF	==	"6"
replace GOVTOF	=	"E12000006"	if GOVTOF	==	"7"
replace GOVTOF	=	"E12000007"	if GOVTOF	==	"8"
replace GOVTOF	=	"E12000008"	if GOVTOF	==	"9"
replace GOVTOF	=	"E12000009"	if GOVTOF	==	"10"
replace GOVTOF	=	"N92000002"	if GOVTOF	==	"13"
replace GOVTOF	=	"S92000003"	if GOVTOF	==	"12"
replace GOVTOF	=	"W92000004"	if GOVTOF	==	"11"
rename GOVTOF areacode

gen t=2

tempfile aps13
save "`aps13'"

use "$data/UKDA-7684-stata/stata/stata13/apsp_jd14_eul_pwta18.dta", clear
keep PWTA18 NPWT18 AGE SEX SATIS HIQUAL11 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOVTOF SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT18 weight
rename PWTA18 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2013

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+12 if (month==1 | month==2)
replace t2=2+12 if (month==3 | month==4)
replace t2=3+12 if (month==5 | month==6)
replace t2=4+12 if (month==7 | month==8)
replace t2=5+12 if (month==9 | month==10)
replace t2=6+12 if (month==11 | month==12)

replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL11<0)
gen hiqual1=(HIQUAL11>=1 & HIQUAL11<=26)
gen hiqual2=( HIQUAL11>=27 & HIQUAL11<=58)
gen hiqual3=( HIQUAL11>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

tostring GOVTOF, replace force
replace GOVTOF	=	"E12000001"	if GOVTOF	==	"1"
replace GOVTOF	=	"E12000002"	if GOVTOF	==	"2" | GOVTOF	== "3"
replace GOVTOF	=	"E12000003"	if GOVTOF	==	"4"
replace GOVTOF	=	"E12000004"	if GOVTOF	==	"5"
replace GOVTOF	=	"E12000005"	if GOVTOF	==	"6"
replace GOVTOF	=	"E12000006"	if GOVTOF	==	"7"
replace GOVTOF	=	"E12000007"	if GOVTOF	==	"8"
replace GOVTOF	=	"E12000008"	if GOVTOF	==	"9"
replace GOVTOF	=	"E12000009"	if GOVTOF	==	"10"
replace GOVTOF	=	"N92000002"	if GOVTOF	==	"13"
replace GOVTOF	=	"S92000003"	if GOVTOF	==	"12"
replace GOVTOF	=	"W92000004"	if GOVTOF	==	"11"
rename GOVTOF areacode

gen t=3

tempfile aps14
save "`aps14'"

use "$data/UKDA-7928-stata/stata/stata13/apsp_jd15_eul_pwta18.dta", clear
keep PWTA18 NPWT18 AGE SEX SATIS HIQUAL15 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOVTOF SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT18 weight
rename PWTA18 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2014

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+18 if (month==1 | month==2)
replace t2=2+18 if (month==3 | month==4)
replace t2=3+18 if (month==5 | month==6)
replace t2=4+18 if (month==7 | month==8)
replace t2=5+18 if (month==9 | month==10)
replace t2=6+18 if (month==11 | month==12)

replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL15<0)
gen hiqual1=(HIQUAL15>=1 & HIQUAL15<=26)
gen hiqual2=( HIQUAL15>=27 & HIQUAL15<=58)
gen hiqual3=( HIQUAL15>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

tostring GOVTOF, replace force
replace GOVTOF	=	"E12000001"	if GOVTOF	==	"1"
replace GOVTOF	=	"E12000002"	if GOVTOF	==	"2" | GOVTOF	== "3"
replace GOVTOF	=	"E12000003"	if GOVTOF	==	"4"
replace GOVTOF	=	"E12000004"	if GOVTOF	==	"5"
replace GOVTOF	=	"E12000005"	if GOVTOF	==	"6"
replace GOVTOF	=	"E12000006"	if GOVTOF	==	"7"
replace GOVTOF	=	"E12000007"	if GOVTOF	==	"8"
replace GOVTOF	=	"E12000008"	if GOVTOF	==	"9"
replace GOVTOF	=	"E12000009"	if GOVTOF	==	"10"
replace GOVTOF	=	"N92000002"	if GOVTOF	==	"13"
replace GOVTOF	=	"S92000003"	if GOVTOF	==	"12"
replace GOVTOF	=	"W92000004"	if GOVTOF	==	"11"
rename GOVTOF areacode

gen t=4

tempfile aps15
save "`aps15'"

use "$data/UKDA-8160-stata/stata/stata13/apsp_jd16_eul_pwta18.dta", clear

keep PWTA18 NPWT18 AGE SEX SATIS HIQUAL15 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT18 weight
rename PWTA18 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2015

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+24 if (month==1 | month==2)
replace t2=2+24 if (month==3 | month==4)
replace t2=3+24 if (month==5 | month==6)
replace t2=4+24 if (month==7 | month==8)
replace t2=5+24 if (month==9 | month==10)
replace t2=6+24 if (month==11 | month==12)

rename GOR9D areacode
replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL15<0)
gen hiqual1=(HIQUAL15>=1 & HIQUAL15<=26)
gen hiqual2=( HIQUAL15>=27 & HIQUAL15<=58)
gen hiqual3=( HIQUAL15>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=5

tempfile aps16
save "`aps16'"

use "$data/UKDA-8331-stata/stata/stata13/apsp_jd17_eul_pwta18.dta", clear
keep PWTA18 NPWT18 AGE SEX SATIS HIQUAL15 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT18 weight
rename PWTA18 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2016

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+30 if (month==1 | month==2)
replace t2=2+30 if (month==3 | month==4)
replace t2=3+30 if (month==5 | month==6)
replace t2=4+30 if (month==7 | month==8)
replace t2=5+30 if (month==9 | month==10)
replace t2=6+30 if (month==11 | month==12)

rename GOR9D areacode
replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL15<0)
gen hiqual1=(HIQUAL15>=1 & HIQUAL15<=26)
gen hiqual2=( HIQUAL15>=27 & HIQUAL15<=58)
gen hiqual3=( HIQUAL15>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=6

tempfile aps17
save "`aps17'"

use "$data/UKDA-8461-stata/stata/stata13/apsp_jd18_eul_pwta18.dta", clear
keep PWTA18 NPWT18 AGE SEX SATIS HIQUAL15 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT18 weight
rename PWTA18 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2017

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+36 if (month==1 | month==2)
replace t2=2+36 if (month==3 | month==4)
replace t2=3+36 if (month==5 | month==6)
replace t2=4+36 if (month==7 | month==8)
replace t2=5+36 if (month==9 | month==10)
replace t2=6+36 if (month==11 | month==12)

rename GOR9D areacode
replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL15<0)
gen hiqual1=(HIQUAL15>=1 & HIQUAL15<=26)
gen hiqual2=( HIQUAL15>=27 & HIQUAL15<=58)
gen hiqual3=( HIQUAL15>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=7

tempfile aps18
save "`aps18'"

use "$data/UKDA-8632-stata/stata/stata13/apsp_jd19_eul_pwta18.dta", clear

keep PWTA18 NPWT18 AGE SEX SATIS HIQUAL15 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT18 weight
rename PWTA18 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2018

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+42 if (month==1 | month==2)
replace t2=2+42 if (month==3 | month==4)
replace t2=3+42 if (month==5 | month==6)
replace t2=4+42 if (month==7 | month==8)
replace t2=5+42 if (month==9 | month==10)
replace t2=6+42 if (month==11 | month==12)

rename GOR9D areacode
replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL15<0)
gen hiqual1=(HIQUAL15>=1 & HIQUAL15<=26)
gen hiqual2=( HIQUAL15>=27 & HIQUAL15<=58)
gen hiqual3=( HIQUAL15>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=8

tempfile aps19
save "`aps19'"

use "$data/UKDA-8789-stata/stata/stata13/apsp_jd20_eul_pwta20.dta", clear

lookfor satis

keep PWTA20 NPWT20 AGE SEX SATIS HIQUAL15 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC10MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT20 weight
rename PWTA20 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2019

gen day=day(newdate)

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+48 if (month==1 | month==2)
replace t2=2+48 if (month==3 | month==4)
replace t2=3+48 if (month==5 | month==6)
replace t2=4+48 if (month==7 | month==8)
replace t2=5+48 if (month==9 | month==10)
replace t2=6+48 if (month==11 | month==12)

rename GOR9D areacode
replace SC10MMJ=99 if SC10MMJ<0
tab SC10MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL15<0)
gen hiqual1=(HIQUAL15>=1 & HIQUAL15<=26)
gen hiqual2=( HIQUAL15>=27 & HIQUAL15<=58)
gen hiqual3=( HIQUAL15>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=9

tempfile aps20
save "`aps20'"

use "$data/UKDA-8928-stata/stata/stata13/apsp_jd21_eul_pwta22.dta", clear

keep PWTA22 NPWT22 AGE SEX SATIS HIQUAL15 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC20MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT22 weight
rename PWTA22 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2020

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+54 if (month==1 | month==2)
replace t2=2+54 if (month==3 | month==4)
replace t2=3+54 if (month==5 | month==6)
replace t2=4+54 if (month==7 | month==8)
replace t2=5+54 if (month==9 | month==10)
replace t2=6+54 if (month==11 | month==12)

gen day=day(newdate)
rename GOR9D areacode
replace SC20MMJ=99 if SC20MMJ<0
tab SC20MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL15<0)
gen hiqual1=(HIQUAL15>=1 & HIQUAL15<=26)
gen hiqual2=( HIQUAL15>=27 & HIQUAL15<=58)
gen hiqual3=( HIQUAL15>58)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=10

tempfile aps21
save "`aps21'"

use "$data/UKDA-9069-stata/stata/stata13/apsp_jd22_eul_pwta22.dta", clear

keep PWTA22 NPWT22 AGE SEX SATIS HIQUAL22 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC20MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT22 weight
rename PWTA22 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2021

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+60 if (month==1 | month==2)
replace t2=2+60 if (month==3 | month==4)
replace t2=3+60 if (month==5 | month==6)
replace t2=4+60 if (month==7 | month==8)
replace t2=5+60 if (month==9 | month==10)
replace t2=6+60 if (month==11 | month==12)

gen day=day(newdate)

rename GOR9D areacode
replace SC20MMJ=99 if SC20MMJ<0
tab SC20MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL22<0)
gen hiqual1=(HIQUAL22>=1 & HIQUAL22<=21)
gen hiqual2=( HIQUAL22>=22 & HIQUAL22<=65)
gen hiqual3=( HIQUAL22>65)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=11

tempfile aps22
save "`aps22'"

use "$data/UKDA-9248-stata/stata/stata13/apsp_jd23_eul_pwta22.dta", clear

keep PWTA22 NPWT22 AGE SEX SATIS HIQUAL22 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC20MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT22 weight
rename PWTA22 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2022

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+66 if (month==1 | month==2)
replace t2=2+66 if (month==3 | month==4)
replace t2=3+66 if (month==5 | month==6)
replace t2=4+66 if (month==7 | month==8)
replace t2=5+66 if (month==9 | month==10)
replace t2=6+66 if (month==11 | month==12)

gen day=day(newdate)

rename GOR9D areacode
replace SC20MMJ=99 if SC20MMJ<0
tab SC20MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL22<0)
gen hiqual1=(HIQUAL22>=1 & HIQUAL22<=21)
gen hiqual2=( HIQUAL22>=22 & HIQUAL22<=65)
gen hiqual3=( HIQUAL22>65)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=12

tempfile aps23
save "`aps23'"

use "$data/apsp_o23s24_eul_pwta22.dta", clear

keep PWTA22 NPWT22 AGE SEX SATIS HIQUAL22 ILODEFR GRSSWK GRSSWK2 HOURPAY MARSTA REFDTE MARDY6 GOR9D SC20MMJ HOME ///
ACTHR ACTHR2 BACTHR BUSHR TOTAC1 TOTHRS IN0792EM IN0792SM INECAC05 LIMACT PUBLICR

keep if HOME>0
gen wfh=(HOME<4)
gen wpfh=(HOME<=2)

gen single=(MARDY6==2)

rename NPWT22 weight
rename PWTA22 weight2

gen healthpr=LIMACT>0

gen newdate=date(REFDTE,"DMY")
gen month=month(newdate)
gen year=year(newdate)
drop if year==2023

gen jan=(month==1)
gen feb=(month==2)
gen mar=(month==3)
gen apr=(month==4)
gen may=(month==5)
gen jun=(month==6)
gen jul=(month==7)
gen aug=(month==8)
gen sep=(month==9)
gen oct=(month==10)
gen nov=(month==11)
gen dec=(month==12)

gen jan_feb=(month==1 | month==2)
gen mar_apr=(month==3 | month==4)
gen may_jun=(month==5 | month==6)
gen jul_aug=(month==7 | month==8)
gen sep_aug=(month==9 | month==10)
gen nov_dec=(month==11 | month==12)

gen t2=1+72 if (month==1 | month==2)
replace t2=2+72 if (month==3 | month==4)
replace t2=3+72 if (month==5 | month==6)
replace t2=4+72 if (month==7 | month==8)
replace t2=5+72 if (month==9 | month==10)
replace t2=6+72 if (month==11 | month==12)

gen day=day(newdate)

rename GOR9D areacode
replace SC20MMJ=99 if SC20MMJ<0
tab SC20MMJ, g(soc_)
gen lowskill= soc_8+soc_9
gen highskill=soc_1+soc_2+soc_3
gen skillmiss=soc_10

keep if AGE>=18 & AGE<=69
rename AGE age
gen hiqual0=(HIQUAL22<0)
gen hiqual1=(HIQUAL22>=1 & HIQUAL22<=21)
gen hiqual2=( HIQUAL22>=22 & HIQUAL22<=65)
gen hiqual3=( HIQUAL22>65)

gen age1=(age<=30)
gen age2=(age>30 & age<=40)
gen age3=(age>40 & age<=50)
gen age4=(age>50 & age<=69)

replace GRSSWK=. if GRSSWK<0
replace GRSSWK2=. if GRSSWK2<0
gen totGRSSWK=GRSSWK+GRSSWK2

replace HOURPAY=. if HOURPAY<0

replace SATIS=. if SATIS<0
egen satovral_std=std(SATIS)

gen uni=(hiqual3==1)
gen female=(SEX==2)
gen inemployment=(ILODEFR==1)
gen unemployed=(ILODEFR==2)

replace areacode="N92000002" if areacode=="N99999999"
replace areacode="S92000003" if areacode=="S99999999"
replace areacode="W92000004" if areacode=="W99999999"

gen t=13

tempfile aps24
save "`aps24'"

clear
use "`aps12'"
append using "`aps13'"
append using "`aps14'"
append using "`aps15'"
append using "`aps16'"
append using "`aps17'"
append using "`aps18'"
append using "`aps19'"
append using "`aps20'"
append using "`aps21'"
append using "`aps22'"
append using "`aps23'"
append using "`aps24'"

gen england=strmatch(areacode, "E12*")
rename PUBLICR publpri

drop if year==.

lab define date 1 "Jan-Feb 2012" 2 "Mar-Apr 2012" 3 "May-Jun 2012" 4 "Jul-Aug 2012" 5 "Sep-Oct 2012" 6 "Nov-Dec 2012" 7 "Jan-Feb 2013" 8 "Mar-Apr 2013" 9 "May-Jun 2013" 10 "Jul-Aug 2013" 11 "Sep-Oct 2013" 12 "Nov-Dec 2013" 13 "Jan-Feb 2014" 14 "Mar-Apr 2014" 15 "May-Jun 2014" 16 "Jul-Aug 2014" 17 "Sep-Oct 2014" 18 "Nov-Dec 2014" 19 "Jan-Feb 2015" 20 "Mar-Apr 2015" 21 "May-Jun 2015" 22 "Jul-Aug 2015" 23 "Sep-Oct 2015" 24 "Nov-Dec 2015" 25 "Jan-Feb 2016" 26 "Mar-Apr 2016" 27 "May-Jun 2016" 28 "Jul-Aug 2016" 29 "Sep-Oct 2016" 30 "Nov-Dec 2016" 31 "Jan-Feb 2017" 32 "Mar-Apr 2017" 33 "May-Jun 2017" 34 "Jul-Aug 2017" 35 "Sep-Oct 2017" 36 "Nov-Dec 2017" 37 "Jan-Feb 2018" 38 "Mar-Apr 2018" 39 "May-Jun 2018" 40 "Jul-Aug 2018" 41 "Sep-Oct 2018" 42 "Nov-Dec 2018" 43 "Jan-Feb 2019" 44 "Mar-Apr 2019" 45 "May-Jun 2019" 46 "Jul-Aug 2019" 47 "Sep-Oct 2019" 48 "Nov-Dec 2019" 49 "Jan-Feb 2020" 50 "Mar-Apr 2020" 51 "May-Jun 2020" 52 "Jul-Aug 2020" 53 "Sep-Oct 2020" 54 "Nov-Dec 2020" 55 "Jan-Feb 2021" 56 "Mar-Apr 2021" 57 "May-Jun 2021" 58 "Jul-Aug 2021" 59 "Sep-Oct 2021" 60 "Nov-Dec 2021" 61 "Jan-Feb 2022" 62 "Mar-Apr 2022" 63 "May-Jun 2022" 64 "Jul-Aug 2022" 65 "Sep-Oct 2022" 66 "Nov-Dec 2022" 67 "Jan-Feb 2023" 68 "Mar-Apr 2023" 69 "May-Jun 2023" 70 "Jul-Aug 2023" 71 "Sep-Oct 2023" 72 "Nov-Dec 2023" 73 "Jan-Feb 2024" 74 "Mar-Apr 2024" 75 "May-Jun 2024" 76 "Jul-Aug 2024" 77 "Sep-Oct 2024" 78 "Nov-Dec 2024"
lab values t2 date

gen tothrs=TOTAC1

replace tothrs=. if tothrs<0
save "$dt1/prediction", replace
