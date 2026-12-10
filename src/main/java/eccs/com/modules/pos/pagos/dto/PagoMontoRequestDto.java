package eccs.com.modules.pos.pagos.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class PagoMontoRequestDto {

    @NotNull
    private Long id_venta;

    @NotNull
    private Integer id_empleado;

    @NotNull
    @DecimalMin(value = "0.01")
    private BigDecimal monto;

}
