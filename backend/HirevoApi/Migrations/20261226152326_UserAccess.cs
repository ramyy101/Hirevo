using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace HirevoApi.Migrations
{
    /// <inheritdoc />
    public partial class UserAccess : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.RenameColumn(
                name: "CvUrl",
                table: "Applications",
                newName: "Owner");

            migrationBuilder.AddColumn<string>(
                name: "Owner",
                table: "SavedJobs",
                type: "nvarchar(450)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "Owner",
                table: "Jobs",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "CvFileName",
                table: "Applications",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "CvFilePath",
                table: "Applications",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.CreateIndex(
                name: "IX_SavedJobs_Owner_JobId",
                table: "SavedJobs",
                columns: new[] { "Owner", "JobId" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_SavedJobs_Owner_JobId",
                table: "SavedJobs");

            migrationBuilder.DropColumn(
                name: "Owner",
                table: "SavedJobs");

            migrationBuilder.DropColumn(
                name: "Owner",
                table: "Jobs");

            migrationBuilder.DropColumn(
                name: "CvFileName",
                table: "Applications");

            migrationBuilder.DropColumn(
                name: "CvFilePath",
                table: "Applications");

            migrationBuilder.RenameColumn(
                name: "Owner",
                table: "Applications",
                newName: "CvUrl");
        }
    }
}
