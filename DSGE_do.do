/// DSGE: RBC Model ///

///1 - Data & Set a Time Variable ///

clear
import excel "~/Documents/<freshgrad/mastermacro lecture/HW3/RealGDPQ.xls", sheet("Sheet1") firstrow
generate quarters=tq(2007q1)+_n-1
format %tq quarters
tsset quarters

generate lgdp=ln(gdp)*100

tsfilter hp y= lgdp, smooth(1600) trend(trend)

tsline lgdp trend
graph save "Graph" "/Users/zhaolong/Documents/<freshgrad/mastermacro lecture/HW3/detrending.gph"

tsline y
graph save "Graph" "/Users/zhaolong/Documents/<freshgrad/mastermacro lecture/HW3/detrended.gph"

///2 - Constraints: Parameters (Caliberated) ////

constraint 1 _b[beta]= 0.98 //1-Intertemporal Discount Factor (Households)
constraint 2 _b[alpha]= 0.5 //2-Input Share Parameter (Firms Production Function)
constraint 3 _b[delta]= 0.05 //3-Depreciation Rate (Firms Production Function)
constraint 4 _b[gamma]= 4.4 //4-Leisure Share Parameter (Households Utility Function)

///3 - Dynamics Equations - Model ////

dsgenl (y = c+i) ///1-National Accounts Equation
	   (F.k = i+(1-{delta})*k) ///2-Capital Equation
	   ((F.c/c) = ({beta}*(1+F.r-{delta}))) ///3-Euler Equation
	   (y = a*k^({alpha})*h^(1-{alpha})) ///4-Production Function
	   (h = (w-{gamma}*c)/w) ///5-Labor Supply
	   (r = {alpha}*y/k) ///6-Returns
	   (w = (1-{alpha})*y/h) ///7-Wages
	   (ln(F.a) = {rho_a}*ln(a)) ///8-Shock in Productivity
	   , constraint(1/4) observed(y) unobserved(c r h w i) endostate(k) exostate(a)
	   
///4 - Steady State Test ////

estat steady, compact
estat stable
estat covariance

///5 - Impulse Response Function ////

irf set irf
irf create responses, replace step(48)
irf graph irf, irf(responses) impulse(a) response(a y i c h r w k) byopts(yrescale)
graph save "Graph" "/Users/zhaolong/Documents/<freshgrad/mastermacro lecture/HW3/Response.gph"

///6 - Forecasting ////

predict dep
label variable dep "GDP-One Step Ahead Prediction"
tsline y dep
graph save "Graph" "/Users/zhaolong/Documents/<freshgrad/mastermacro lecture/HW3/Prediction.gph"
	   
estimates store dsge_est
tsappend, add(16)
forecast create dsgemodel, replace
forecast estimates dsge_est
forecast solve, prefix(d1_) begin(tq(2025q4))
label variable d1_y "Forecast"
tsline d1_y y,tline(2025q3) yline(0)
graph save "Graph" "/Users/zhaolong/Documents/<freshgrad/mastermacro lecture/HW3/Forecasting.gph"
