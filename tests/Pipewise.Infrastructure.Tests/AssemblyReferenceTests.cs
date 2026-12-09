namespace Pipewise.Infrastructure.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Infrastructure", Pipewise.Infrastructure.AssemblyReference.Assembly.GetName().Name);
    }
}
