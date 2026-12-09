namespace Pipewise.Connectors.Datasets.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Connectors.Datasets", Pipewise.Connectors.Datasets.AssemblyReference.Assembly.GetName().Name);
    }
}
