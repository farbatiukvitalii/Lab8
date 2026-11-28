#pragma once

#include <string>

#include <glm/mat4x4.hpp>

class Shader {
public:
    Shader(const std::string& vertexPath, const std::string& fragmentPath);
    ~Shader();

    Shader(const Shader&) = delete;
    Shader& operator=(const Shader&) = delete;

    void use() const;
    void setFloat(const std::string& name, float value) const;
    void setMat4(const std::string& name, const glm::mat4& value) const;

private:
    unsigned int programId_ = 0;

    static std::string readTextFile(const std::string& path);
    static unsigned int compileShader(unsigned int type, const std::string& source, const std::string& debugName);
};
