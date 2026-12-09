namespace Pipewise.Modules.Optimization.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Modules.Optimization", Pipewise.Modules.Optimization.AssemblyReference.Assembly.GetName().Name);
    }
}
