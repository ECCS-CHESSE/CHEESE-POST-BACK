package eccs.com.modules.pos.cancelaciones.dto;
import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CancelarRequestDTO {



    @NotNull
    private String motivo_cancelacion;

    // Lombok genera set_producto_...() y Jackson lo leeria como "_producto_...".
    // @JsonProperty fuerza el nombre real que manda Angular.
    @JsonProperty("is_producto_cancelacion_fue_elaborado")
    private boolean is_producto_cancelacion_fue_elaborado;

    @NotNull
    private int id_empleado;

    @NotNull
    private int id_venta;
}
