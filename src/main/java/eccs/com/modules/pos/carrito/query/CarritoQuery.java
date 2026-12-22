package eccs.com.modules.pos.carrito.query;

import eccs.com.modules.pos.carrito.entity.CarritoEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public interface CarritoQuery extends JpaRepository<CarritoEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_carrito_cambiar_cantidad(:id_sucursal, :id_venta_info, :id_cantidad)", nativeQuery = true)
    List<Map<String, Object>> cambiarCantidad(
        @Param("id_sucursal") Integer id_sucursal,
        @Param("id_venta_info") Integer id_venta_info,
        @Param("id_cantidad") Integer id_cantidad
    );
}
