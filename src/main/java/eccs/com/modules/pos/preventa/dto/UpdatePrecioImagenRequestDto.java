package eccs.com.modules.pos.preventa.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class UpdatePrecioImagenRequestDto {
    /** id de eccs_producto_servicio_precios (el "id" que devuelve fn_get_precios_pizzas). */
    @NotNull
    private Integer id_precio;

    @NotNull
    private Integer id_sucursal;

    /** Key de S3 generada por /pos/imagenes/upload-url, ej. productos_tamanos/uuid.webp */
    @NotBlank
    @Pattern(regexp = "^productos_tamanos/[a-f0-9-]{36}\\.(jpg|png|webp|gif)$", message = "imagen inválida")
    private String imagen;
}
