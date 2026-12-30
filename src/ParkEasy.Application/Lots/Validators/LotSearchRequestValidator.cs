using FluentValidation;
using ParkEasy.Application.Lots.DTOs;

namespace ParkEasy.Application.Lots.Validators;

public sealed class LotSearchRequestValidator
    : AbstractValidator<LotSearchRequest>
{
    public LotSearchRequestValidator()
    {
        RuleFor(x => x.Page)
            .GreaterThanOrEqualTo(1);

        RuleFor(x => x.PageSize)
            .InclusiveBetween(1, 50)
            .WithMessage("Page size must be between 1 and 50.");

        RuleFor(x => x.AvailableTo)
            .NotNull()
            .When(x => x.AvailableFrom.HasValue)
            .WithMessage("AvailableTo is required when AvailableFrom is provided.");

        RuleFor(x => x.AvailableFrom)
            .NotNull()
            .When(x => x.AvailableTo.HasValue)
            .WithMessage("AvailableFrom is required when AvailableTo is provided.");

        RuleFor(x => x)
            .Must(x =>
                !x.AvailableFrom.HasValue ||
                !x.AvailableTo.HasValue ||
                x.AvailableTo > x.AvailableFrom)
            .WithMessage("AvailableTo must be later than AvailableFrom.");

        RuleFor(x => x.SortBy)
            .Must(value =>
                !string.IsNullOrWhiteSpace(value) &&
                (value.Equals("Name", StringComparison.OrdinalIgnoreCase) ||
                 value.Equals("Address", StringComparison.OrdinalIgnoreCase)))
            .WithMessage("SortBy must be Name or Address.");

        RuleFor(x => x.SortDirection)
            .Must(value =>
                !string.IsNullOrWhiteSpace(value) &&
                (value.Equals("asc", StringComparison.OrdinalIgnoreCase) ||
                 value.Equals("desc", StringComparison.OrdinalIgnoreCase)))
            .WithMessage("SortDirection must be asc or desc.");
    }
}
