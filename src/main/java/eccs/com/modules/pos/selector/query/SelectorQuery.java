package eccs.com.modules.pos.selector.query;

import eccs.com.modules.pos.selector.entity.SelectorEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public interface SelectorQuery extends JpaRepository<SelectorEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_get_selector_especialidades(:id_producto, :id_sucursal, :id_venta, :id_empleado, :precio, :tamano, :producto_descripcion, :id_precio)", nativeQuery = true)
    List<Map<String, Object>> getSelectorEspecialidades(
        @Param("id_producto") Integer id_producto,
        @Param("id_sucursal") Integer id_sucursal,
        @Param("id_venta") Integer id_venta,
        @Param("id_empleado") Integer id_empleado,
        @Param("precio") Double precio,
        @Param("tamano") String tamano,
        @Param("producto_descripcion") String producto_descripcion,
        @Param("id_precio") Long id_precio
    );
}
