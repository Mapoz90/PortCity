// Clean Up frees the city surface when the room ends.
if (surface_exists(city_surface)) surface_free(city_surface);
if (surface_exists(skid_surface)) surface_free(skid_surface);
