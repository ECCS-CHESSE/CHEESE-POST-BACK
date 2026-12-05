package eccs.com.modules.pos.cancelaciones.dto;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CancelarRequestDTO {



    @NotNull
    private String motivo_cancelacion;

    @NotNull
    private boolean is_producto_cancelacion_fue_elaborado;

    @NotNull
    private int id_empleado;

    @NotNull
    private int id_venta;
}
