---@class RenderTarget
---@field handle render_target
---@field width integer
---@field height integer

local M = {}

M.MATERIAL_GRAYSCALE = "grayscale"
M.MATERIAL_VIGNETTE = "vignette"
M.MATERIAL_CUSTOM_RT = "custom_rt"

M.MSG_SET_EFFECT = hash("set_effect")

---The render script in the update function goes through all effects
---if an effect has the flag set to true, apply it
M.effects = {
	{
		material = M.MATERIAL_GRAYSCALE,
		enabled = true,
		params = { amount = 1.0 },
		pack = function(p, cb)
			cb.grayscale_params = vmath.vector4(p.amount, 0, 0, 0)
		end,
	},
	{
		material = M.MATERIAL_VIGNETTE,
		enabled = true,
		params = {
			intensity = 2,
			radius = 0.75,
			softness = 0.45,
			color = vmath.vector4(0, 0, 0, 1),
		},
		pack = function(param, constant)
			constant.vignette_params =
				vmath.vector4(param.intensity, param.radius, param.softness, 0)
			constant.vignette_color = param.color
		end,
	},
}

--- Creates a new render target.
---@return RenderTarget
function M.create_new_rt()
	local width = render.get_window_width()
	local height = render.get_window_height()

	local color_params = {
		format = graphics.TEXTURE_FORMAT_RGBA,
		width = width,
		height = height,
		min_filter = graphics.TEXTURE_FILTER_LINEAR,
		mag_filter = graphics.TEXTURE_FILTER_LINEAR,
		u_wrap = graphics.TEXTURE_WRAP_CLAMP_TO_EDGE,
		v_wrap = graphics.TEXTURE_WRAP_CLAMP_TO_EDGE,
	}

	local depth_params = {
		format = graphics.TEXTURE_FORMAT_DEPTH,
		width = width,
		height = height,
	}

	local rt = {
		handle = render.render_target({
			[graphics.BUFFER_TYPE_COLOR0_BIT] = color_params,
			[graphics.BUFFER_TYPE_DEPTH_BIT] = depth_params,
		}),

		width = width,
		height = height,
	}

	return setmetatable(rt, {
		__index = M,
	})
end

function M:init_rt()
	render.set_render_target(self.handle)
	render.set_viewport(0, 0, self.width, self.height)
end

function M:draw_rt(predicate, constants)
	render.set_render_target(render.RENDER_TARGET_DEFAULT)
	render.set_viewport(0, 0, self.width, self.height)

	render.set_view(vmath.matrix4())
	render.set_projection(
		vmath.matrix4_orthographic(-0.5, 0.5, -0.5, 0.5, -1, 1)
	)

	render.enable_texture(0, self.handle, graphics.BUFFER_TYPE_COLOR0_BIT)
	render.draw(predicate, { constants = constants })
	render.disable_texture(0)
end

--- Resizes the render target to match the current window size.
---@return boolean True if the size was changed, otherwise false.
function M:resize_rt()
	local width = render.get_window_width()
	local height = render.get_window_height()

	if self.width == width and self.height == height then
		return false
	end

	render.set_render_target_size(self.handle, width, height)

	self.width = width
	self.height = height

	return true
end

--- Copies the contents of another render target into this render target.
---@param predicate render_predicate Predicate used to draw the fullscreen quad.
---@param source_rt RenderTarget Source render target.
---@param material string|hash|nil Optional material override.
---@param constants
function M:copy_rt(predicate, source_rt, material, constants)
	render.set_render_target(self.handle)
	render.set_viewport(0, 0, self.width, self.height)
	render.set_view(vmath.matrix4())
	render.set_projection(
		vmath.matrix4_orthographic(-0.5, 0.5, -0.5, 0.5, -1, 1)
	)
	render.enable_texture(0, source_rt.handle, graphics.BUFFER_TYPE_COLOR0_BIT)

	if material then
		render.enable_material(material)
	end
	render.draw(predicate, { constants = constants })

	if material then
		render.disable_material()
	end

	render.disable_texture(0)
	render.set_render_target(render.RENDER_TARGET_DEFAULT)
end

function M:delete()
	if self.handle then
		render.delete_render_target(self.handle)
		self.handle = nil
	end
end

return M
