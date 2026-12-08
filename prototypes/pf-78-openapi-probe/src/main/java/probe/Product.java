package probe;
import be.appify.prefab.core.annotations.*;
import be.appify.prefab.core.annotations.operation.*;
import be.appify.prefab.core.annotations.rest.RestEndpoint;
import be.appify.prefab.core.service.Reference;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import org.jspecify.annotations.Nullable;
import org.springframework.data.annotation.Id;
import org.springframework.data.annotation.Version;
import static be.appify.prefab.core.annotations.operation.Filter.Operator.*;

@Aggregate
@GetById
@GetList(sorted = @SortOrder(property = "name"))
@Delete
public record Product(
        @Id Reference<Product> id,
        @Version long version,
        @NotBlank @Size(max = 255) @Filter(operator = FULL_TEXT, parameter = "query") String name,
        @Nullable @Text String description,
        @NotBlank @Size(max = 100) @Filter(operator = EQUAL) String brand,
        @NotNull @Filter(operator = EQUAL) Reference<Category> category,
        @NotNull @Positive @Decimal(precision = 12, scale = 2)
        @Filter(operator = GREATER_THAN_OR_EQUAL) @Filter(operator = LESS_THAN_OR_EQUAL) BigDecimal price,
        @Min(0) @Max(1000) int stock,
        boolean active,
        Status status,
        @Nullable LocalDate availableFrom,
        @Nullable @Email String contact
) {
    public enum Status { DRAFT, PUBLISHED, RETIRED }

    @Create
    public Product(@NotBlank @Size(max = 255) String name, @Nullable String description,
            @NotBlank @Size(max = 100) String brand, @NotNull Reference<Category> category,
            @NotNull @Positive @Decimal(precision = 12, scale = 2) BigDecimal price,
            @Min(0) @Max(1000) int stock, Status status, @Nullable LocalDate availableFrom,
            @Nullable @Email String contact) {
        this(Reference.create(), 0L, name, description, brand, category, price, stock, true, status,
                availableFrom, contact);
    }

    @Update
    public Product describe(@NotBlank @Size(max = 255) String name, @Nullable String description) {
        return new Product(id, version, name, description, brand, category, price, stock, active, status,
                availableFrom, contact);
    }

    @RestEndpoint(path = "/price")
    @Update
    public Product reprice(@NotNull @Positive @Decimal(precision = 12, scale = 2) BigDecimal price) {
        return new Product(id, version, name, description, brand, category, price, stock, active, status,
                availableFrom, contact);
    }
}
