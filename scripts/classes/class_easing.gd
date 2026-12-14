# res://scripts/utilities/class_easing.gd
class_name Easing


# Easing functions, which is moving from one variable to another using a certain movement type
# We can see easing functions in action in easing_main.tscn, or on the website https://easings.net
# Note that most of these can be achieved using the tween functions within godot


# For the function which doe not have _lerp, the variables are expected
	# t is expected to be in range [0.0, 1.0]
	# All functions return a value in [0.0, 1.0]
# For the functions which do have _lerp, 
	# t1<t2, x1<x2,
	# All functions return a value in [x1, x2]


# -----------------
# Linear
# -----------------

## [param t] ([code]float[/code]) : current time[br]
static func linear(t: float) -> float:
	return t

# ------------------
# Sinus
# ------------------
## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param amplitude] ([code]float[/code]) : amplitude of the sinus wave[br]
static func sinus(t1: float, t2: float, amplitude: float) -> float:

	return amplitude * sin(t1/t2 * TAU)

# -----------------
# Quadratic
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_quad(t: float) -> float:
	return t * t

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_quad(t: float) -> float:
	return 1.0 - (1.0 - t) * (1.0 - t)

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_quad(t: float) -> float:
	if t < 0.5:
		return 2.0 * t * t
	return 1.0 - pow(-2.0 * t + 2.0, 2) / 2.0


# -----------------
# Cubic
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_cubic(t: float) -> float:
	return t * t * t

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_cubic(t: float) -> float:
	return 1.0 - pow(1.0 - t, 3)

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_cubic(t: float) -> float:
	if t < 0.5:
		return 4.0 * t * t * t
	return 1.0 - pow(-2.0 * t + 2.0, 3) / 2.0


# -----------------
# Quartic
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_quart(t: float) -> float:
	return pow(t, 4)

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_quart(t: float) -> float:
	return 1.0 - pow(1.0 - t, 4)

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_quart(t: float) -> float:
	if t < 0.5:
		return 8.0 * pow(t, 4)
	return 1.0 - pow(-2.0 * t + 2.0, 4) / 2.0


# -----------------
# Quintic
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_quint(t: float) -> float:
	return pow(t, 5)

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_quint(t: float) -> float:
	return 1.0 - pow(1.0 - t, 5)

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_quint(t: float) -> float:
	if t < 0.5:
		return 16.0 * pow(t, 5)
	return 1.0 - pow(-2.0 * t + 2.0, 5) / 2.0


# -----------------
# Sine
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_sine(t: float) -> float:
	return 1.0 - cos((t * PI) / 2.0)

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_sine(t: float) -> float:
	return sin((t * PI) / 2.0)

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_sine(t: float) -> float:
	return -(cos(PI * t) - 1.0) / 2.0


# -----------------
# Exponential
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_expo(t: float) -> float:
	if t == 0.0:
		return 0.0
	return pow(2.0, 10.0 * t - 10.0)

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_expo(t: float) -> float:
	if t == 1.0:
		return 1.0
	return 1.0 - pow(2.0, -10.0 * t)

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_expo(t: float) -> float:
	if t == 0.0:
		return 0.0
	if t == 1.0:
		return 1.0
	if t < 0.5:
		return pow(2.0, 20.0 * t - 10.0) / 2.0
	return (2.0 - pow(2.0, -20.0 * t + 10.0)) / 2.0


# -----------------
# Circular
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_circ(t: float) -> float:
	return 1.0 - sqrt(1.0 - t * t)

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_circ(t: float) -> float:
	return sqrt(1.0 - pow(t - 1.0, 2))

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_circ(t: float) -> float:
	if t < 0.5:
		return (1.0 - sqrt(1.0 - pow(2.0 * t, 2))) / 2.0
	return (sqrt(1.0 - pow(-2.0 * t + 2.0, 2)) + 1.0) / 2.0
	
	
# -----------------
# Back
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_back(t: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	return c3 * t * t * t - c1 * t * t

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_back(t: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	return 1.0 + c3 * pow(t - 1.0, 3) + c1 * pow(t - 1.0, 2)

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_back(t: float) -> float:
	var c1 := 1.70158
	var c2 := c1 * 1.525
	
	if t < 0.5:
		return (pow(2.0 * t, 2) * ((c2 + 1.0) * 2.0 * t - c2)) / 2.0
	return (pow(2.0 * t - 2.0, 2) * ((c2 + 1.0) * (t * 2.0 - 2.0) + c2) + 2.0) / 2.0


# -----------------
# Elastic
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_in_elastic(t: float) -> float:
	if t == 0.0:
		return 0.0
	if t == 1.0:
		return 1.0
	
	var c4 := (2.0 * PI) / 3.0
	return -pow(2.0, 10.0 * t - 10.0) * sin((t * 10.0 - 10.75) * c4)

## [param t] ([code]float[/code]) : current time[br]
static func ease_out_elastic(t: float) -> float:
	if t == 0.0:
		return 0.0
	if t == 1.0:
		return 1.0
	
	var c4 := (2.0 * PI) / 3.0
	return pow(2.0, -10.0 * t) * sin((t * 10.0 - 0.75) * c4) + 1.0

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_elastic(t: float) -> float:
	if t == 0.0:
		return 0.0
	if t == 1.0:
		return 1.0
	
	var c5 := (2.0 * PI) / 4.5
	
	if t < 0.5:
		return -(pow(2.0, 20.0 * t - 10.0) * sin((20.0 * t - 11.125) * c5)) / 2.0
	return (pow(2.0, -20.0 * t + 10.0) * sin((20.0 * t - 11.125) * c5)) / 2.0 + 1.0


# -----------------
# Bounce
# -----------------
## [param t] ([code]float[/code]) : current time[br]
static func ease_out_bounce(t: float) -> float:
	var n1 := 7.5625
	var d1 := 2.75
	
	if t < 1.0 / d1:
		return n1 * t * t
	elif t < 2.0 / d1:
		t -= 1.5 / d1
		return n1 * t * t + 0.75
	elif t < 2.5 / d1:
		t -= 2.25 / d1
		return n1 * t * t + 0.9375
	else:
		t -= 2.625 / d1
		return n1 * t * t + 0.984375

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_bounce(t: float) -> float:
	return 1.0 - ease_out_bounce(1.0 - t)

## [param t] ([code]float[/code]) : current time[br]
static func ease_in_out_bounce(t: float) -> float:
	if t < 0.5:
		return (1.0 - ease_out_bounce(1.0 - 2.0 * t)) / 2.0
	return (1.0 + ease_out_bounce(2.0 * t - 1.0)) / 2.0
	

# -----------------
# Lerp wrappers (t1, t2 -> normalized t; x1..x2 -> interpolated value)
# -----------------
## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : end time[br]
static func _norm_t(t1: float, t2: float) -> float:
	if t2 == 0.0:
		return 0.0
	return clamp(t1 / t2, 0.0, 1.0)

## [param eased_t] ([code]float[/code]) : eased time[br]
## [param x1] ([code]float[/code]) : start value[br]
## [param x2] ([code]float[/code]) : end value[br]
static func _lerp_eased(eased_t: float, x1: float, x2: float) -> float:
	return x1 + (x2 - x1) * eased_t


# Linear
## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func linear_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(linear(_norm_t(t1, t2)), x1, x2)

# Quadratic
## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_quad_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_quad(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_quad_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_quad(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_quad_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_quad(_norm_t(t1, t2)), x1, x2)

# Cubic
## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_cubic_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_cubic(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_cubic_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_cubic(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_cubic_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_cubic(_norm_t(t1, t2)), x1, x2)

# Quartic
## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_quart_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_quart(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_quart_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_quart(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_quart_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_quart(_norm_t(t1, t2)), x1, x2)

# Quintic
## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_quint_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_quint(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_quint_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_quint(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_quint_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_quint(_norm_t(t1, t2)), x1, x2)

# Sine

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_sine_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_sine(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_sine_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_sine(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_sine_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_sine(_norm_t(t1, t2)), x1, x2)

# Exponential

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_expo_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_expo(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_expo_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_expo(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_expo_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_expo(_norm_t(t1, t2)), x1, x2)

# Circular

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_circ_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_circ(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_circ_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_circ(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_circ_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_circ(_norm_t(t1, t2)), x1, x2)

# Back

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_back_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_back(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_back_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_back(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_back_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_back(_norm_t(t1, t2)), x1, x2)

# Elastic
## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_elastic_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_elastic(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_elastic_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_elastic(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_elastic_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_elastic(_norm_t(t1, t2)), x1, x2)

# Bounce

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_out_bounce_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_out_bounce(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_bounce_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_bounce(_norm_t(t1, t2)), x1, x2)

## [param t1] ([code]float[/code]) : current time[br]
## [param t2] ([code]float[/code]) : total time[br]
## [param x1] ([code]float[/code]) : starting value[br]
## [param x2] ([code]float[/code]) : ending value[br]
static func ease_in_out_bounce_lerp(t1: float, t2: float, x1: float, x2: float) -> float:
	return _lerp_eased(ease_in_out_bounce(_norm_t(t1, t2)), x1, x2)
