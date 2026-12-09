namespace Pipewise.AI.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.AI", Pipewise.AI.AssemblyReference.Assembly.GetName().Name);
    }
}
