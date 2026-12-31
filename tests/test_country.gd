class_name TestCountry
extends Reference
## Lets every test scene run on any country: add its id, such as "MY", to the
## arguments after "--". Indonesia is the default.


static func id():
	for argument in OS.get_cmdline_args():
		for country in Countries.all():
			if country["id"] == argument:
				return argument
	return Countries.all()[0]["id"]


## The arguments without the country.
static func args():
	var result = PoolStringArray()
	var on = false
	for argument in OS.get_cmdline_args():
		if on and argument != id():
			result.append(argument)
		on = on or argument == "--"
	return result


static func create(country_id = id()):
	for country in Countries.all():
		if country["id"] == country_id:
			return (load(country["scene"])).instance()
	return null


## Has the country opened all the way? On a console its parts begin to move one
## after the other.
static func opened(world):
	if not world._built or world.get_tree().paused:
		return false
	for child in world.get_children():
		if child is WorldOpening and not (child._motions.empty() and child._at >= child._steps.size()):
			return false
	return true
