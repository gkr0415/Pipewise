namespace Pipewise.Connectors.GitHub.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Connectors.GitHub", Pipewise.Connectors.GitHub.AssemblyReference.Assembly.GetName().Name);
    }
}
