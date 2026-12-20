package eccs.com.modules.pos.preventa.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class UpdateCodigoPedidoRequestDto {
    @NotNull
    private Integer id_sucursal;

    @NotNull
    private Integer id_venta;

    /** Código del pedido en la plataforma (Didi, Uber) o en la app móvil. Letras, números, guion y #. */
    @NotBlank
    @Pattern(regexp = "^[A-Za-z0-9#-]{3,30}$", message = "codigo inválido")
    private String codigo;
}
