class Chained
	# Inherits from BasicObject so that methods added to Object or Kernel, even
	# after this file is loaded, are still recorded instead of being called here.
	class DSL < BasicObject
		undef_method(*(instance_methods - %i( __send__ __id__ )))

		def initialize
			@chain = []
		end

		def method_missing(name, *args, &block)
			@chain << [name, args, block]
			self
		end

		# Keep keyword arguments as keywords when replaying the chain on Ruby 3+
		ruby2_keywords :method_missing if respond_to?(:ruby2_keywords, true)

		def to_proc
			chain = @chain
			size = chain.size
			::Proc.new do |val|
				i = 0
				while i < size
					name, args, block = chain[i]
					val = val.send(name, *args, &block)
					i += 1
				end
				val
			end
		end
	end

	def self.begin
		DSL.new
	end
end

def chained
	Chained.begin
end
