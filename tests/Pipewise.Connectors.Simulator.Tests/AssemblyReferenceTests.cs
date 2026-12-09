namespace Pipewise.Connectors.Simulator.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Connectors.Simulator", Pipewise.Connectors.Simulator.AssemblyReference.Assembly.GetName().Name);
    }
}
