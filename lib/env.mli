module type KEY = Map.OrderedType

module type S = sig
  type key
  type 'a t

  val empty : 'a t
  val add : key -> 'a -> 'a t -> 'a t
  val find_opt : key -> 'a t -> 'a option
end

module Make (K : KEY) : S with type key = K.t
module String_env : S with type key = string
