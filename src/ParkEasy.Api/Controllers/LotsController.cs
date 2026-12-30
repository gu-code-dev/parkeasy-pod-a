using FluentValidation;

using Microsoft.AspNetCore.Mvc;

using ParkEasy.Application.Lots;
using ParkEasy.Application.Lots.DTOs;

namespace ParkEasy.Api.Controllers;

[ApiController]
[Route("api/v1/lots")]
public sealed class LotsController : ControllerBase
{
    private readonly LotService _lotService;

    public LotsController(LotService lotService)
    {
        _lotService = lotService;
    }

    [HttpGet]
    [ProducesResponseType(typeof(PagedResult<LotDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ValidationProblemDetails), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Search(
        [FromQuery] LotSearchRequest request,
        CancellationToken cancellationToken)
    {
        try
        {
            var result = await _lotService.SearchAsync(
                request,
                cancellationToken);

            return Ok(result);
        }
        catch (ValidationException exception)
        {
            var errors = exception.Errors
                .GroupBy(error => error.PropertyName)
                .ToDictionary(
                    group => group.Key,
                    group => group.Select(error => error.ErrorMessage).ToArray());

            var problem = new ValidationProblemDetails(errors)
            {
                Status = StatusCodes.Status400BadRequest,
                Title = "Validation failed",
                Detail = "One or more validation errors occurred."
            };

            return BadRequest(problem);
        }
    }

    [HttpGet("{id:guid}")]
    [ProducesResponseType(typeof(LotDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetById(
        Guid id,
        CancellationToken cancellationToken)
    {
        var lot = await _lotService.GetByIdAsync(
            id,
            cancellationToken);

        if (lot is null)
        {
            return NotFound(new ProblemDetails
            {
                Status = StatusCodes.Status404NotFound,
                Title = "Lot not found",
                Detail = $"No lot exists with ID '{id}'."
            });
        }

        return Ok(lot);
    }

    [HttpGet("{id:guid}/slots")]
    [ProducesResponseType(typeof(IReadOnlyList<SlotDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ProblemDetails), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetSlots(
        Guid id,
        CancellationToken cancellationToken)
    {
        var slots = await _lotService.GetSlotsAsync(
            id,
            cancellationToken);

        if (slots is null)
        {
            return NotFound(new ProblemDetails
            {
                Status = StatusCodes.Status404NotFound,
                Title = "Lot not found",
                Detail = $"No lot exists with ID '{id}'."
            });
        }

        return Ok(slots);
    }
}