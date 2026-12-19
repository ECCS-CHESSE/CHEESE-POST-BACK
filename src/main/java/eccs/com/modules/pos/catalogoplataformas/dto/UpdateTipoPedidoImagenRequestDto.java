package eccs.com.modules.pos.catalogoplataformas.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class UpdateTipoPedidoImagenRequestDto {
    /** id de eccs_tipo_pedido. */
    @NotNull
    private Integer id_tipo_pedido;

    @NotNull
    private Integer id_sucursal;

    /** Key de S3 generada por /pos/imagenes/upload-url, ej. plataformas/uuid.webp */
    @NotBlank
    @Pattern(regexp = "^plataformas/[a-f0-9-]{36}\\.(jpg|png|webp|gif)$", message = "imagen inválida")
    private String imagen;
}
