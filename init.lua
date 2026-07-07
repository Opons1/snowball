core.override_item("default:snow", {
	on_use = function(itemstack, user, pointed_thing)
		local pos = user:get_pos()
		local dir = user:get_look_dir()
		local yaw = user:get_look_yaw()

		if pos and dir then
			if type(user) == "userdata" then
				pos.y = pos.y + 1.5
			end

			local obj = core.add_entity(pos, "snowball:snow")
			itemstack:take_item()
			if obj then
				obj:set_velocity({x=dir.x * 35, y=dir.y * 35, z=dir.z * 35})
				obj:set_acceleration({x=dir.x * -3, y=-10, z=dir.z * -3})
				obj:set_yaw(yaw + math.pi)
				local ent = obj:get_luaentity()
				if ent then
					ent.player = ent.player or user
				end
			end
		end
		return itemstack
	end,
})

local SNOWBALL = {
	physical = false,
	timer = 0,
	visual = "wielditem",
	textures = {"default:snow"},
	visual_size = {x=0.5, y=0.5,},
	lastpos= {},
	collisionbox = {0, 0, 0, 0, 0, 0},
}

local knockback_strength = 3

local function handle_snowball_hit(snowball_obj, target_obj)
	local vel = snowball_obj:get_velocity()
	local dir = vector.normalize(vel or {x = 0, y = 0, z = 0})
	
	local knockback_vel = {
		x = dir.x * knockback_strength,
		y = dir.y * knockback_strength,
		z = dir.z * knockback_strength,
	}
	target_obj:add_velocity(knockback_vel)

	core.sound_play("default_snow_footstep", {pos = snowball_obj:get_pos(), gain = 0.8})
	snowball_obj:remove()
end

SNOWBALL.on_step = function(self, dtime)
	self.timer = self.timer + dtime
	local pos = self.object:get_pos()
	local node = core.get_node(pos)

	if self.timer > 0.07 then
		local objs = core.get_objects_inside_radius({x = pos.x, y = pos.y, z = pos.z}, 1.2)

		for k, obj in pairs(objs) do
			if obj ~= self.object and obj ~= self.player then
				local ent = obj:get_luaentity()
				if ent then
					if ent.name ~= "snowball:snow" and ent.name ~= "__builtin:item" then
						handle_snowball_hit(self.object, obj)
						return
					end
				else
					handle_snowball_hit(self.object, obj)
					return
				end
			end
		end
	end

	if self.lastpos.x ~= nil then
		if core.registered_nodes[node.name] and core.registered_nodes[node.name].walkable then
			core.sound_play("default_snow_footstep", {pos = self.lastpos, gain = 0.8})
			self.object:remove()
			return
		end
	end
	self.lastpos = {x = pos.x, y = pos.y, z = pos.z}
end

core.register_entity("snowball:snow", SNOWBALL)

