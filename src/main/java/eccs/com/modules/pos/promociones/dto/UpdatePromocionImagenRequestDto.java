package eccs.com.modules.pos.promociones.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class UpdatePromocionImagenRequestDto {

    /** id de eccs_promociones. */
    @NotNull
    private Integer id_promocion;

    @NotNull
    private Integer id_sucursal;

    /** Key de S3 generada por /pos/imagenes/upload-url, ej. promociones/uuid.webp */
    @NotBlank
    @Pattern(regexp = "^promociones/[a-f0-9-]{36}\\.(jpg|png|webp|gif)$", message = "imagen inválida")
    private String imagen;
}
