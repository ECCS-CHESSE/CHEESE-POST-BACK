package eccs.com.modules.pos.venta.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class ActualizarComentarioOrdenRequestDto {

    @NotNull private Integer id_sucursal;
    @NotNull private Integer id_venta;
    @NotNull private Integer id_pc;
    @Size(max = 500) private String comentario;
}
