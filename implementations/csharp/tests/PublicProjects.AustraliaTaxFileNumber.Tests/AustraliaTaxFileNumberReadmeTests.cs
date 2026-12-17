// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class AustraliaTaxFileNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "123 456 782";
        if (AustraliaTaxFileNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(AustraliaTaxFileNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(AustraliaTaxFileNumberError error) => error switch
        {
                AustraliaTaxFileNumberError.Characters => "This number contains characters that are not allowed.",
                AustraliaTaxFileNumberError.Length => "This number has the wrong number of characters.",
                AustraliaTaxFileNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                AustraliaTaxFileNumberError.Date => "The date of birth in this number is not a real date.",
                AustraliaTaxFileNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = AustraliaTaxFileNumber.Validate("\u00a723 456 782");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(AustraliaTaxFileNumber id) => $"stored {id.Value.Length} characters";

        var id = AustraliaTaxFileNumber.Parse("123 456 782");
        Assert.Equal("123456782", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("123456782", AustraliaTaxFileNumber.Compact("123 456 782"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["123 456 782", "\u00a723 456 782", ""];
        var accepted = inputs.Where(AustraliaTaxFileNumber.IsValid).ToArray();
        Assert.Equal(new[] { "123 456 782" }, accepted);

        var problems = inputs.Select(AustraliaTaxFileNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<AustraliaTaxFileNumberException>(() => AustraliaTaxFileNumber.Parse("\u00a723 456 782"));
        Assert.Equal(AustraliaTaxFileNumberError.Characters, thrown.Error);
        Assert.False(AustraliaTaxFileNumber.TryParse("\u00a723 456 782", out _));
    }
}
