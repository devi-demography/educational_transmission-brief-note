********************************************************************************************
* Project : Educational Transmission in India between mothers and daughters 
* Data : National Family Health Survey (NFHS), round 5
* Author : Devikrishna 
********************************************************************************************

* Set directory 
* Download the load the NFHS 5 data. Contact IIPS Mumbai for data 

********************************************************************************************

*keep necessary varuables 

keep stateid prim_key hhid fs208* dm007 fs316 fs307 fs102_1 fs102_2 dm008 fs317 fs308 fs209_15 
fs209_1 fs209_13 fs209_12 fs209_5 fs209_14 fs209_11 fs209_10 fs209_9 fs209_8 fs209_7 fs209_6 
fs209_4 fs209_3 fs209_2 dm012 dm013 dm010 mpce_quintile fs204_1 fs204_13 fs204_12 fs204_11 
fs204_9 fs204_10 fs204_19 fs204_18 fs204_17 fs204_2 fs204_3 fs204_16 fs204_15 fs204_4 fs204_5 
fs204_6 fs204_14 fs204_7 fs204_8 stateindividualweight indiaindividualweight dm005


********************************************************************************************

*mi set commands 
mi set wide
input _mi_miss
end

********************************************************************************************

*reshape the data from wide to long
mi reshape long fs208_ fs209_ fs204_ , i(hhid prim_key) j(slno)

describe

********************************************************************************************

*label variables 
label variable fs208_ "years of schooling_child"
label variable fs204_ "daughter/son"
label define fs209_1 1 "less than primary(1-4)" 2 "primary completed(5-7)" 3 "middle completed(8-9)" 4 "secondary school/matriculation" 5 "higher secondary/intermediate/senior" 6 "diploma and certificate holders" 7 "graduate degree BA BSc BCom" 8 "post graduate degree" 9 " professional courses"
label values fs209_ fs209_1


*keeping only daughters 
keep if fs204_==2
ta fs204_, m
ta fs209_ fs204_ , m

*dropping missing data
drop if fs209_==.
drop if fs209_==.d
drop if fs209_==.r

********************************************************************************************

*recoding highest level of mother education. Missing data is added to less than primary education 
recode fs317 (2=2 "primary completed(5-7)") (3=3 "middle school completed (8-9)") (4=4 "secondary/matriculation complete") (5=5 "higher secondary/intermediate/senior") (6=6 "diploma and certificate holders") (7=7 "graduate degree") (8=8 "post graduate degree") (9=9 "professional course") (else=1 "less than primary"), gen(mother_edu)
ta mother_edu


********************************************************************************************

*recode 
recode mother_edu (1=1 "less than primary") (2=2 "primary completed") (3=3 "middle school completed") (4=4 "secondary completed") (5=5 "higher secondary completed") (else=6 "higher education"), gen(motheredu)

recode fs209_ (1=1 "less than primary") (2=2 "primary completed") (3=3 "middle school completed") (4=4 "secondary completed") (5=5 "higher secondary completed") (else=6 "higher education"), gen(childedu)


********************************************************************************************

*ordered logistic regression 
h ologit
ologit childedu i.motheredu [aw= indiaindividualweight], or


*install omodel
search omodel
omodel logit childedu motheredu

********************************************************************************************

*margins - predicted probability
margins, at(motheredu=(1/6)) predict (outcome(1)) atmeans, [aw=indiaindividualweight]
margins, at(motheredu=(1/6)) predict (outcome(2)) atmeans, [aw=indiaindividualweight]
margins, at(motheredu=(1/6)) predict (outcome(3)) atmeans, [aw=indiaindividualweight]
margins, at(motheredu=(1/6)) predict (outcome(4)) atmeans, [aw=indiaindividualweight]
margins, at(motheredu=(1/6)) predict (outcome(5)) atmeans, [aw=indiaindividualweight]
margins, at(motheredu=(1/6)) predict (outcome(6)) atmeans, [aw=indiaindividualweight]

********************************************************************************************

*bysort by caste
bysort dm013: ologit childedu i.motheredu [aw= indiaindividualweight], or
********************************************************************************************
*          Fin.           *