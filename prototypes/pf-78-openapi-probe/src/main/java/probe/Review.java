package probe;
import be.appify.prefab.core.annotations.Aggregate;
import be.appify.prefab.core.annotations.operation.*;
import be.appify.prefab.core.service.Reference;
import jakarta.validation.constraints.*;
import org.springframework.data.annotation.Id;
import org.springframework.data.annotation.Version;

@Aggregate
@GetById
@GetList(sorted = @SortOrder(property = "rating"))
@Delete
public record Review(
        @Id Reference<Review> id,
        @Version long version,
        @Parent @NotNull Reference<Product> product,
        @Min(1) @Max(5) int rating,
        @NotBlank @Size(max = 500) String text
) {
    @Create
    public Review(@NotNull Reference<Product> product, @Min(1) @Max(5) int rating, @NotBlank @Size(max = 500) String text) {
        this(Reference.create(), 0L, product, rating, text);
    }
}
