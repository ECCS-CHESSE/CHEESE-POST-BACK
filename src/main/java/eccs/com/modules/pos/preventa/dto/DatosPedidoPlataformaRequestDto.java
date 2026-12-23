package eccs.com.modules.pos.preventa.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class DatosPedidoPlataformaRequestDto {
    @NotNull
    private Integer id;
}
