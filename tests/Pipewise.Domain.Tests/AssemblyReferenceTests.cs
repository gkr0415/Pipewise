namespace Pipewise.Domain.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Domain", Pipewise.Domain.AssemblyReference.Assembly.GetName().Name);
    }
}
